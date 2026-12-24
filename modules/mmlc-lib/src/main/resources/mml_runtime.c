#include <fcntl.h>
#include <stdint.h>
#include <stdio.h>
#include <stdatomic.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <sys/types.h>
#include <sys/uio.h>
#include <sys/wait.h>
#include <unistd.h>

#if defined(__clang__) || defined(__GNUC__)
#define FORCE_INLINE __attribute__((always_inline))
#else
#define FORCE_INLINE
#endif

static void mml_panic(const char *msg)
{
    write(STDERR_FILENO, "panic: ", 7);
    write(STDERR_FILENO, msg, strlen(msg));
    write(STDERR_FILENO, "\n", 1);
    abort();
}

static void mml_sys_oom_abort(void)
{
    mml_panic("out of memory");
}

static int32_t checked_length(size_t length)
{
    if (length > INT32_MAX)
        mml_panic("length exceeds Int32 range");
    return (int32_t)length;
}

// --- String Struct ---
typedef struct String
{
    int32_t length;
    char *data;
} String;

// --- Array Structs ---
typedef struct IntArray
{
    int32_t length;
    int32_t *data;
} IntArray;

typedef struct StringArray
{
    int32_t length;
    String *data;
} StringArray;

typedef struct FloatArray
{
    int32_t length;
    float *data;
} FloatArray;

typedef struct DoubleArray
{
    int32_t length;
    double *data;
} DoubleArray;

// --- Random Number Generator ---
typedef struct
{
    uint64_t state;
} RngImpl;

typedef RngImpl *Rng;

static atomic_uint_fast64_t rng_random_counter;

static Rng rng_from_state(uint64_t seed)
{
    Rng rng = (Rng)malloc(sizeof(RngImpl));
    if (!rng)
        mml_sys_oom_abort();
    rng->state = seed;
    return rng;
}

Rng rng_new(int32_t seed)
{
    return rng_from_state((uint64_t)(int64_t)seed);
}

Rng rng_new_random()
{
    uint64_t seed = (uint64_t)time(NULL);
    seed ^= ((uint64_t)getpid()) << 32;
    uint64_t sequence =
        atomic_fetch_add_explicit(&rng_random_counter, 1, memory_order_relaxed) + 1;
    seed ^= sequence * UINT64_C(0x9e3779b97f4a7c15);
    return rng_from_state(seed);
}

static uint64_t rng_next_bits(Rng rng)
{
    if (!rng)
        mml_panic("rng_next called with null Rng");

    rng->state += UINT64_C(0x9e3779b97f4a7c15);
    uint64_t z = rng->state;
    z = (z ^ (z >> 30)) * UINT64_C(0xbf58476d1ce4e5b9);
    z = (z ^ (z >> 27)) * UINT64_C(0x94d049bb133111eb);
    z = z ^ (z >> 31);
    return z;
}

int32_t rng_next(Rng rng)
{
    return (int32_t)(rng_next_bits(rng) & UINT64_C(0x7fffffff));
}

int32_t rng_between(Rng rng, int32_t min, int32_t max)
{
    if (max <= min)
        mml_panic("rng_between called with max <= min");

    uint64_t width = (uint64_t)((int64_t)max - (int64_t)min);
    uint64_t value = rng_next_bits(rng);
    return (int32_t)((int64_t)min + (int64_t)(value % width));
}

// --- Output Buffer ---
typedef struct
{
    size_t capacity;
    size_t length;
    char *data;
    int fd;
} BufferImpl;

typedef BufferImpl *Buffer;



Buffer mkBuffer()
{
    Buffer b = (Buffer)malloc(sizeof(BufferImpl));
    if (!b)
        mml_sys_oom_abort();
    b->capacity = 1024*8;
    b->length = 0;
    b->fd = STDOUT_FILENO;
    b->data = (char *)malloc(b->capacity);
    if (!b->data)
        mml_sys_oom_abort();
    return b;
}

Buffer mkBufferWithFd(int fd)
{
    Buffer b = (Buffer)malloc(sizeof(BufferImpl));
    if (!b)
        mml_sys_oom_abort();
    b->capacity = 4096;
    b->length = 0;
    b->fd = fd;
    b->data = (char *)malloc(b->capacity);
    if (!b->data)
        mml_sys_oom_abort();
    return b;
}

Buffer mkBufferWithFdAndSize(int fd, int32_t size)
{
    Buffer b = (Buffer)malloc(sizeof(BufferImpl));
    if (!b)
        mml_sys_oom_abort();
    b->capacity = size > 0 ? (size_t)size : 4096;
    b->length = 0;
    b->fd = fd;
    b->data = (char *)malloc(b->capacity);
    if (!b->data)
        mml_sys_oom_abort();
    return b;
}

Buffer mkBufferWithSize(int32_t size)
{
    Buffer b = (Buffer)malloc(sizeof(BufferImpl));
    if (!b)
        mml_sys_oom_abort();
    b->capacity = size > 0 ? (size_t)size : 4096;
    b->length = 0;
    b->fd = STDOUT_FILENO;
    b->data = (char *)malloc(b->capacity);
    if (!b->data)
        mml_sys_oom_abort();
    return b;
}

static Buffer stdout_buffer = NULL;

static Buffer get_stdout_buffer(void)
{
    if (!stdout_buffer)
        stdout_buffer = mkBuffer();
    return stdout_buffer;
}

void flush(Buffer b)
{
    if (b && b->data && b->length > 0)
    {
        write(b->fd, b->data, b->length);
        b->length = 0;
    }
}

void mml_sys_flush()
{
    Buffer out = get_stdout_buffer();
    if (out)
        flush(out);
}



// Buffered I/O mutates the pending output; each append stays within the fixed allocation.
FORCE_INLINE static void buffer_write_bytes(Buffer b, const char *data, size_t length)
{
    if (!b || !data)
        return;

    while (length > 0)
    {
        if (b->length == b->capacity)
            flush(b);

        size_t available = b->capacity - b->length;
        size_t chunk = length < available ? length : available;
        memcpy(b->data + b->length, data, chunk);
        b->length += chunk;
        data += chunk;
        length -= chunk;
    }
}

FORCE_INLINE void buffer_write(Buffer b, String s)
{
    buffer_write_bytes(b, s.data, s.length);
}

FORCE_INLINE void buffer_writeln(Buffer b, String s)
{
    buffer_write(b, s);
    buffer_write_bytes(b, "\n", 1);
}

FORCE_INLINE void buffer_write_byte(Buffer b, int32_t value)
{
    char byte = (char)((unsigned char)value);
    buffer_write_bytes(b, &byte, 1);
}

FORCE_INLINE static size_t format_int32(char *buffer, size_t size, int32_t value)
{
    if (!buffer || size == 0)
        return 0;

    char digits[10];
    size_t d = 0;
    size_t pos = 0;
    uint32_t abs_value = (uint32_t)value;

    if (value < 0)
    {
        if (pos + 1 >= size)
            return 0;
        buffer[pos++] = '-';
        // Unsigned subtraction also represents the magnitude of INT32_MIN.
        abs_value = UINT32_C(0) - (uint32_t)value;
    }

    // Every uint32_t magnitude fits in ten decimal digits, including zero.
    do
    {
        uint32_t q = abs_value / 10;
        uint32_t r = abs_value - q * 10;
        digits[d++] = (char)('0' + r);
        abs_value = q;
    } while (abs_value > 0);

    if (pos + d >= size)
        return 0;

    while (d > 0)
        buffer[pos++] = digits[--d];

    return pos;
}

FORCE_INLINE static size_t format_int64(char *buffer, size_t size, int64_t value)
{
    if (!buffer || size == 0)
        return 0;

    char digits[24];
    size_t d = 0;
    size_t pos = 0;
    uint64_t abs_value = (uint64_t)value;

    if (value < 0)
    {
        if (pos + 1 >= size)
            return 0;
        buffer[pos++] = '-';
        abs_value = UINT64_C(0) - (uint64_t)value;
    }

    if (abs_value == 0)
    {
        if (pos + 1 >= size)
            return 0;
        buffer[pos++] = '0';
        return pos;
    }

    while (abs_value > 0 && d < sizeof(digits))
    {
        uint64_t q = abs_value / 10;
        uint64_t r = abs_value - q * 10;
        digits[d++] = (char)('0' + r);
        abs_value = q;
    }

    if (pos + d >= size)
        return 0;

    while (d > 0)
    {
        buffer[pos++] = digits[--d];
    }

    return pos;
}

FORCE_INLINE void buffer_write_int(Buffer b, int32_t value)
{
    if (!b)
        return;

    char buf[12];
    size_t len = format_int32(buf, sizeof(buf), value);
    if (len == 0)
        return;

    buffer_write_bytes(b, buf, len);
}

FORCE_INLINE void buffer_writeln_int(Buffer b, int32_t value)
{
    if (!b)
        return;

    char buf[12];
    size_t len = format_int32(buf, sizeof(buf), value);
    if (len == 0)
        return;

    buffer_write_bytes(b, buf, len);
    buffer_write_bytes(b, "\n", 1);
}

FORCE_INLINE void buffer_write_float(Buffer b, float value)
{
    if (!b)
        return;
    char buf[32];
    int len = snprintf(buf, sizeof(buf), "%g", (double)value);
    if (len <= 0)
        return;
    buffer_write_bytes(b, buf, len);
}

FORCE_INLINE void buffer_writeln_float(Buffer b, float value)
{
    if (!b)
        return;
    char buf[32];
    int len = snprintf(buf, sizeof(buf), "%g", (double)value);
    if (len <= 0)
        return;
    buffer_write_bytes(b, buf, len);
    buffer_write_bytes(b, "\n", 1);
}

// --- Read a line from stdin ---
String readline()
{
    mml_sys_flush();
    size_t size = 1024;
    char *buffer = (char *)malloc(size);
    if (!buffer)
        mml_sys_oom_abort();

    if (fgets(buffer, size, stdin))
    {
        buffer[strcspn(buffer, "\n")] = 0;
        return (String){checked_length(strlen(buffer)), buffer};
    }

    // Check if we hit EOF
    if (feof(stdin))
    {
        clearerr(stdin); // Clear the EOF flag
    }

    free(buffer);
    return (String){0, NULL};
}

// --- Print a string (no newline) ---
void print(String str)
{
    Buffer out = get_stdout_buffer();
    if (out)
    {
        buffer_write(out, str);
    }
    else if (str.data)
        write(STDOUT_FILENO, str.data, str.length);
}

// --- StringBuilder ---
typedef struct
{
    size_t capacity;
    size_t length;
    char *buffer;
} StringBuilder;

StringBuilder *string_builder_new(size_t initial_capacity)
{
    StringBuilder *sb = (StringBuilder *)malloc(sizeof(StringBuilder));
    if (!sb)
        mml_sys_oom_abort();

    sb->buffer = (char *)malloc(initial_capacity);
    if (!sb->buffer)
        mml_sys_oom_abort();

    sb->capacity = initial_capacity;
    sb->length = 0;
    return sb;
}

void string_builder_append(StringBuilder *sb, String str)
{
    if (!sb || !str.data)
        return;

    checked_length(sb->length + (size_t)str.length);
    if (sb->length + str.length >= sb->capacity)
    {
        sb->capacity *= 2;
        char *new_buffer = (char *)realloc(sb->buffer, sb->capacity);
        if (!new_buffer)
            mml_sys_oom_abort();
        sb->buffer = new_buffer;
    }
    memcpy(sb->buffer + sb->length, str.data, str.length);
    sb->length += str.length;
    sb->buffer[sb->length] = '\0';
}

String string_builder_finalize(StringBuilder *sb)
{
    if (!sb)
        return (String){0, NULL};

    checked_length(sb->length);
    char *data = (char *)malloc(sb->length + 1);
    if (!data)
        mml_sys_oom_abort();

    String result = {checked_length(sb->length), data};
    memcpy(result.data, sb->buffer, sb->length);
    result.data[result.length] = '\0';
    free(sb->buffer);
    free(sb);
    return result;
}

// --- Print a string with newline ---
void println(String str)
{
    Buffer out = get_stdout_buffer();
    if (out)
    {
        buffer_writeln(out, str);
    }
    else if (str.data)
    {
        struct iovec iov[2];
        iov[0].iov_base = str.data;
        iov[0].iov_len = str.length;
        iov[1].iov_base = "\n";
        iov[1].iov_len = 1;
        writev(STDOUT_FILENO, iov, 2);
    }
    else
    {
        write(STDOUT_FILENO, "\n", 1);
    }
}

// --- Substring ---
String substring(String s, int32_t start, int32_t len)
{
    if (start < 0 || len < 0)
        mml_panic("substring: negative index or length");
    if (start >= s.length || !s.data)
        return (String){0, NULL};
    if (len > s.length - start)
        len = s.length - start;

    char *new_data = (char *)malloc((size_t)len + 1);
    if (!new_data)
        mml_sys_oom_abort();

    memcpy(new_data, s.data + start, len);
    new_data[len] = '\0';
    return (String){len, new_data};
}

// --- Free String Memory ---
void free_string(String str)
{
    if (str.data)
    {
        free(str.data);
    }
}

// --- String Concatenation ---
String concat(String a, String b)
{
    // Return empty string if either input is invalid
    if (!a.data && !b.data)
        return (String){0, NULL};

    // If one string is empty, return a copy of the other
    if (!a.data)
        return substring(b, 0, b.length);
    if (!b.data)
        return substring(a, 0, a.length);

    // Allocate memory for the combined string
    int32_t total_length = checked_length((size_t)a.length + (size_t)b.length);
    char *new_data = (char *)malloc((size_t)total_length + 1);
    if (!new_data)
        mml_sys_oom_abort();

    // Copy both strings
    memcpy(new_data, a.data, a.length);
    memcpy(new_data + a.length, b.data, b.length);
    new_data[total_length] = '\0';

    return (String){total_length, new_data};
}

_Bool str_eq(String a, String b)
{
    if (a.length != b.length)
        return 0;
    if (a.length == 0)
        return 1;
    if (a.data == b.data)
        return 1;
    if (!a.data || !b.data)
        return 0;
    return memcmp(a.data, b.data, a.length) == 0;
}

String str_strip_margin(String s)
{
    if (!s.data || s.length == 0)
        return (String){0, NULL};

    char *new_data = (char *)malloc((size_t)s.length + 1);
    if (!new_data)
        mml_sys_oom_abort();

    int32_t read_pos = 0;
    int32_t write_pos = 0;

    while (read_pos < s.length)
    {
        int32_t line_start = read_pos;
        int32_t line_end = read_pos;
        int32_t pipe_pos = s.length;

        while (line_end < s.length && s.data[line_end] != '\n')
        {
            if (pipe_pos == s.length && s.data[line_end] == '|')
                pipe_pos = line_end;
            line_end++;
        }

        int32_t copy_start = (pipe_pos < line_end) ? pipe_pos + 1 : line_start;
        int32_t copy_len = line_end - copy_start;
        if (copy_len > 0)
        {
            memcpy(new_data + write_pos, s.data + copy_start, copy_len);
            write_pos += copy_len;
        }

        if (line_end < s.length)
        {
            new_data[write_pos] = s.data[line_end];
            write_pos++;
            line_end++;
        }

        read_pos = line_end;
    }

    new_data[write_pos] = '\0';
    return (String){checked_length(write_pos), new_data};
}

// --- Floating-point to Integer Conversions ---
// Truncate toward zero or panic if the result cannot fit in Int. Float widens exactly
// to double. The open bounds admit fractions at either endpoint and reject NaN.
static int32_t checked_truncate_to_int(double value, const char *error)
{
    if (!(value > (double)INT32_MIN - 1.0 && value < (double)INT32_MAX + 1.0))
        mml_panic(error);
    return (int32_t)value;
}

int32_t float_to_int(float value)
{
    return checked_truncate_to_int(value, "float_to_int: integer out of range");
}

int32_t double_to_int(double value)
{
    return checked_truncate_to_int(value, "double_to_int: integer out of range");
}

// --- Integer to String Conversion ---
String int64_to_str(int64_t value)
{
    char buffer[32];
    size_t length = format_int64(buffer, sizeof(buffer), value);
    char *data = (char *)malloc(length + 1);
    if (!data)
        mml_sys_oom_abort();
    memcpy(data, buffer, length);
    data[length] = '\0';
    return (String){(int32_t)length, data};
}

String int_to_str(int32_t value)
{
    char buffer[12];
    size_t length = format_int32(buffer, sizeof(buffer), value);
    char *data = (char *)malloc(length + 1);
    if (!data)
        mml_sys_oom_abort();
    memcpy(data, buffer, length);
    data[length] = '\0';
    return (String){(int32_t)length, data};
}

// --- Float to String Conversion ---
String float_to_str(float value)
{
    char buf[32];
    int len = snprintf(buf, sizeof(buf), "%g", (double)value);
    if (len <= 0)
    {
        char *data = (char *)malloc(2);
        if (!data)
            mml_sys_oom_abort();
        data[0] = '0';
        data[1] = '\0';
        return (String){1, data};
    }
    char *data = (char *)malloc((size_t)len + 1);
    if (!data)
        mml_sys_oom_abort();
    memcpy(data, buf, len + 1);
    return (String){len, data};
}

// Copies borrowed bytes into an owned String, retaining embedded NUL bytes.
static String copy_string_bytes(const char *bytes, size_t length)
{
    int32_t string_length = checked_length(length);
    char *data = (char *)malloc(length + 1);
    if (!data)
        mml_sys_oom_abort();
    memcpy(data, bytes, length);
    data[length] = '\0';
    return (String){string_length, data};
}

// --- Scalar and Native String Conversions ---
String int8_to_str(int8_t value)
{
    return int_to_str(value);
}

String int16_to_str(int16_t value)
{
    return int_to_str(value);
}

String double_to_str(double value)
{
    char buffer[32];
    int length = snprintf(buffer, sizeof(buffer), "%.17g", value);
    if (length < 0 || (size_t)length >= sizeof(buffer))
        mml_panic("double_to_str: formatting failed");
    return copy_string_bytes(buffer, (size_t)length);
}

// Formats a value with `digits` decimals, as `%.*f` does. The length grows with `digits` and with
// the value's integer digits (309 for 1e308), so it is measured before allocating. A negative digit
// count panics, and so does one whose result could reach INT32_MAX bytes. A String's int32_t length
// caps the result at INT32_MAX bytes, and Darwin's snprintf rejects a result of exactly that
// length.
String double_to_str_fixed(double value, int32_t digits)
{
    if (digits < 0)
        mml_panic("to_str_fixed: negative digit count");
    // snprintf returns an int and cannot report a result longer than INT_MAX bytes, so the bound is
    // checked before calling snprintf. The 312 reserved bytes are a sign, at most 309 integer
    // digits, the decimal point, and one byte that keeps the result below Darwin's INT32_MAX limit.
    if (digits > INT32_MAX - 312)
        mml_panic("to_str_fixed: digit count exceeds the String length bound");
    int length = snprintf(NULL, 0, "%.*f", digits, value);
    if (length < 0)
        mml_panic("to_str_fixed: formatting failed");
    char *data = (char *)malloc((size_t)length + 1);
    if (!data)
        mml_sys_oom_abort();
    snprintf(data, (size_t)length + 1, "%.*f", digits, value);
    return (String){checked_length((size_t)length), data};
}

String float_to_str_fixed(float value, int32_t digits)
{
    return double_to_str_fixed(value, digits);
}

String sizet_to_str(size_t value)
{
    char buffer[32];
    int length = snprintf(buffer, sizeof(buffer), "%zu", value);
    if (length < 0 || (size_t)length >= sizeof(buffer))
        mml_panic("sizet_to_str: formatting failed");
    return copy_string_bytes(buffer, (size_t)length);
}

String bool_to_str(_Bool value)
{
    return value ? copy_string_bytes("true", 4) : copy_string_bytes("false", 5);
}

String char_to_str(int8_t value)
{
    char byte = (char)value;
    return copy_string_bytes(&byte, 1);
}

String unit_to_str(void)
{
    return copy_string_bytes("()", 2);
}

String cstring_to_str(const char *value)
{
    if (!value)
        mml_panic("cstring_to_str: null CString");
    return copy_string_bytes(value, strlen(value));
}

// --- String to Integer Conversion (strict) ---
int32_t str_to_int(String s)
{
    if (!s.data || s.length == 0)
        mml_panic("str_to_int: empty string");

    int32_t i = 0;
    int sign = 1;
    if (s.data[0] == '-' || s.data[0] == '+')
    {
        sign = (s.data[0] == '-') ? -1 : 1;
        i = 1;
    }

    if (i >= s.length)
        mml_panic("str_to_int: no digits after sign");

    int64_t value = 0;
    int64_t limit = sign < 0 ? -(int64_t)INT32_MIN : INT32_MAX;
    for (; i < s.length; i++)
    {
        char c = s.data[i];
        if (c < '0' || c > '9')
            mml_panic("str_to_int: non-digit character");
        int digit = c - '0';
        if (value > (limit - digit) / 10)
            mml_panic("str_to_int: integer out of range");
        value = (value * 10) + digit;
    }

    return (int32_t)(value * sign);
}

// --- File Handling ---

// Helper: convert MML String to null-terminated C string
char *to_cstr(String s)
{
    char *cstr = (char *)malloc((size_t)s.length + 1);
    if (!cstr)
        mml_sys_oom_abort();
    memcpy(cstr, s.data, s.length);
    cstr[s.length] = '\0';
    return cstr;
}

int open_file(const char *path, const char *mode)
{
    int flags = (!strcmp(mode, "r")) ? O_RDONLY : O_WRONLY | O_CREAT | O_TRUNC;
    return open(path, flags, 0644);
}

int open_file_read(String path)
{
    char *cpath = to_cstr(path);
    if (!cpath)
        return -1;
    int fd = open(cpath, O_RDONLY, 0);
    free(cpath);
    return fd;
}

int open_file_write(String path)
{
    char *cpath = to_cstr(path);
    if (!cpath)
        return -1;
    int fd = open(cpath, O_WRONLY | O_CREAT | O_TRUNC, 0644);
    free(cpath);
    return fd;
}

int open_file_append(String path)
{
    char *cpath = to_cstr(path);
    if (!cpath)
        return -1;
    int fd = open(cpath, O_WRONLY | O_CREAT | O_APPEND, 0644);
    free(cpath);
    return fd;
}

ssize_t read_file(int fd, char *buffer, size_t size)
{
    return read(fd, buffer, size);
}

ssize_t write_file(int fd, const char *buffer, size_t size)
{
    return write(fd, buffer, size);
}

void close_file(int fd)
{
    close(fd);
}

String read_line_fd(int fd)
{
    if (fd == STDIN_FILENO)
        mml_sys_flush();
    size_t size = 1024;
    size_t len = 0;
    char *buffer = (char *)malloc(size);
    if (!buffer)
        mml_sys_oom_abort();

    char c;
    while (read(fd, &c, 1) == 1 && c != '\n')
    {
        checked_length(len + 1);
        if (len + 1 >= size)
        {
            size *= 2;
            char *new_buf = (char *)realloc(buffer, size);
            if (!new_buf)
                mml_sys_oom_abort();
            buffer = new_buf;
        }
        buffer[len++] = c;
    }
    buffer[len] = '\0';
    return (String){checked_length(len), buffer};
}

// --- Process Execution ---
int run_process(const char *cmd, char *const argv[])
{
    pid_t pid = fork();
    if (pid == 0)
    {
        execvp(cmd, argv);
        exit(1);
    }
    int status;
    waitpid(pid, &status, 0);
    return WEXITSTATUS(status);
}

int run_process_with_output(const char *cmd, char *const argv[], char *output, size_t size)
{
    int pipefd[2];
    if (pipe(pipefd) == -1)
        return -1;

    pid_t pid = fork();
    if (pid == 0)
    {
        close(pipefd[0]);
        dup2(pipefd[1], STDOUT_FILENO);
        close(pipefd[1]);
        execvp(cmd, argv);
        exit(1);
    }
    close(pipefd[1]);
    ssize_t bytes = read(pipefd[0], output, size - 1);
    close(pipefd[0]);
    if (bytes > 0)
        output[bytes] = '\0';
    int status;
    waitpid(pid, &status, 0);
    return WEXITSTATUS(status);
}

/** Check the index before a read or write. Missing storage or an out-of-range index
 *  prints the array type, index and length to stderr and exits with status 1.
 */
FORCE_INLINE static void check_array_index(const char *type, const void *data,
                                           int32_t length, int32_t idx)
{
    if (!data || idx < 0 || idx >= length)
    {
        fprintf(stderr, "%s index out of bounds: %lld (length: %lld)\n",
                type, (long long)idx, (long long)length);
        fflush(stderr);
        exit(1);
    }
}

// --- IntArray Functions ---
FORCE_INLINE IntArray ar_int_new(int32_t size)
{
    if (size <= 0)
        return (IntArray){0, NULL};

    int32_t *storage = (int32_t *)malloc((size_t)size * sizeof(int32_t));
    if (!storage)
        mml_sys_oom_abort();

    return (IntArray){size, storage};
}

/** Fill every element of a borrowed array; empty arrays require no writes. */
FORCE_INLINE void ar_int_fill(IntArray arr, int32_t value)
{
    for (int32_t i = 0; i < arr.length; ++i)
        arr.data[i] = value;
}

FORCE_INLINE void ar_int_set(IntArray arr, int32_t idx, int32_t value)
{
    check_array_index("IntArray", arr.data, arr.length, idx);
    arr.data[idx] = value;
}

FORCE_INLINE void unsafe_ar_int_set(IntArray arr, int32_t idx, int32_t value)
{
    arr.data[idx] = value;
}

FORCE_INLINE int32_t ar_int_get(IntArray arr, int32_t idx)
{
    check_array_index("IntArray", arr.data, arr.length, idx);
    return arr.data[idx];
}

FORCE_INLINE int32_t unsafe_ar_int_get(IntArray arr, int32_t idx)
{
    return arr.data[idx];
}

FORCE_INLINE int32_t ar_int_len(IntArray arr)
{
    return arr.length;
}

// --- StringArray Functions ---
FORCE_INLINE StringArray ar_str_new(int32_t size)
{
    if (size <= 0)
        return (StringArray){0, NULL};

    String *storage = (String *)malloc((size_t)size * sizeof(String));
    if (!storage)
        mml_sys_oom_abort();

    // Initialize owned storage in place so every slot is safe to read and destroy.
    for (int32_t i = 0; i < size; i++)
        storage[i] = (String){0, NULL};

    return (StringArray){size, storage};
}

FORCE_INLINE void ar_str_set(StringArray arr, int32_t idx, String value)
{
    check_array_index("StringArray", arr.data, arr.length, idx);
    arr.data[idx] = value;
}

FORCE_INLINE String ar_str_get(StringArray arr, int32_t idx)
{
    check_array_index("StringArray", arr.data, arr.length, idx);
    return arr.data[idx];
}

FORCE_INLINE int32_t ar_str_len(StringArray arr)
{
    return arr.length;
}

// --- FloatArray Functions ---
FORCE_INLINE FloatArray ar_float_new(int32_t size)
{
    if (size <= 0)
        return (FloatArray){0, NULL};

    float *storage = (float *)malloc((size_t)size * sizeof(float));
    if (!storage)
        mml_sys_oom_abort();

    return (FloatArray){size, storage};
}

FORCE_INLINE void ar_float_set(FloatArray arr, int32_t idx, float value)
{
    check_array_index("FloatArray", arr.data, arr.length, idx);
    arr.data[idx] = value;
}

FORCE_INLINE void unsafe_ar_float_set(FloatArray arr, int32_t idx, float value)
{
    arr.data[idx] = value;
}

FORCE_INLINE float ar_float_get(FloatArray arr, int32_t idx)
{
    check_array_index("FloatArray", arr.data, arr.length, idx);
    return arr.data[idx];
}

FORCE_INLINE float unsafe_ar_float_get(FloatArray arr, int32_t idx)
{
    return arr.data[idx];
}

FORCE_INLINE int32_t ar_float_len(FloatArray arr)
{
    return arr.length;
}

// --- DoubleArray Functions ---
/** Allocates uninitialized doubles. Nonpositive sizes give an empty array. */
FORCE_INLINE DoubleArray ar_double_new(int32_t size)
{
    if (size <= 0)
        return (DoubleArray){0, NULL};

    double *storage = (double *)malloc((size_t)size * sizeof(double));
    if (!storage)
        mml_sys_oom_abort();

    return (DoubleArray){size, storage};
}

FORCE_INLINE void ar_double_set(DoubleArray arr, int32_t idx, double value)
{
    check_array_index("DoubleArray", arr.data, arr.length, idx);
    arr.data[idx] = value;
}

FORCE_INLINE void unsafe_ar_double_set(DoubleArray arr, int32_t idx, double value)
{
    arr.data[idx] = value;
}

FORCE_INLINE double ar_double_get(DoubleArray arr, int32_t idx)
{
    check_array_index("DoubleArray", arr.data, arr.length, idx);
    return arr.data[idx];
}

FORCE_INLINE double unsafe_ar_double_get(DoubleArray arr, int32_t idx)
{
    return arr.data[idx];
}

FORCE_INLINE int32_t ar_double_len(DoubleArray arr)
{
    return arr.length;
}

void __mml_sys_hole(int64_t start_line, int64_t start_col, int64_t end_line, int64_t end_col)
{
    mml_sys_flush();
    fprintf(
        stderr,
        "not implemented at [%lld:%lld]-[%lld:%lld]\n",
        (long long)start_line,
        (long long)start_col,
        (long long)end_line,
        (long long)end_col
    );
    fflush(stderr);
    exit(1);
}

// --- Memory Management Free Functions ---
// Note: With compile-time ownership tracking (witness booleans), these functions
// are only called when the value is actually owned. No runtime __cap check needed.

void __free_String(String s)
{
    if (s.data)
        free(s.data);
}

void __free_Buffer(Buffer b)
{
    if (b)
    {
        if (b->data)
            free(b->data);
        free(b);
    }
}

void __free_Rng(Rng rng)
{
    if (rng)
        free(rng);
}

void __free_IntArray(IntArray arr)
{
    if (arr.data)
        free(arr.data);
}

void __free_StringArray(StringArray arr)
{
    if (arr.data)
    {
        for (int32_t i = 0; i < arr.length; i++)
        {
            __free_String(arr.data[i]);
        }
        free(arr.data);
    }
}

void __free_FloatArray(FloatArray arr)
{
    if (arr.data)
        free(arr.data);
}

void __free_DoubleArray(DoubleArray arr)
{
    if (arr.data)
        free(arr.data);
}

void mml_free_raw(void *p)
{
    if (p)
        free(p);
}

// --- Memory Management Clone Functions ---

String __clone_String(String s)
{
    if (!s.data || s.length == 0)
        return (String){0, NULL};

    char *new_data = (char *)malloc((size_t)s.length + 1);
    if (!new_data)
        mml_sys_oom_abort();

    memcpy(new_data, s.data, s.length);
    new_data[s.length] = '\0';
    return (String){s.length, new_data};
}

StringArray mml_args_to_array(int argc, char **argv)
{
    int32_t user_argc = (argc > 1) ? (int32_t)(argc - 1) : 0;
    StringArray arr = ar_str_new(user_argc);

    for (int32_t i = 0; i < user_argc; i++)
    {
        char *raw = argv[i + 1];
        String borrowed = (String){checked_length(strlen(raw)), raw};
        ar_str_set(arr, i, __clone_String(borrowed));
    }

    return arr;
}

Buffer __clone_Buffer(Buffer b)
{
    if (!b)
        return NULL;

    Buffer new_b = (Buffer)malloc(sizeof(BufferImpl));
    if (!new_b)
        mml_sys_oom_abort();

    new_b->capacity = b->capacity;
    new_b->length = b->length;
    new_b->fd = b->fd;
    new_b->data = (char *)malloc(b->capacity);
    if (!new_b->data)
        mml_sys_oom_abort();
    memcpy(new_b->data, b->data, b->length);
    return new_b;
}

Rng __clone_Rng(Rng rng)
{
    if (!rng)
        return NULL;

    Rng new_rng = (Rng)malloc(sizeof(RngImpl));
    if (!new_rng)
        mml_sys_oom_abort();

    new_rng->state = rng->state;
    return new_rng;
}

IntArray __clone_IntArray(IntArray arr)
{
    if (!arr.data || arr.length <= 0)
        return (IntArray){0, NULL};

    int32_t *new_data = (int32_t *)malloc((size_t)arr.length * sizeof(int32_t));
    if (!new_data)
        mml_sys_oom_abort();

    memcpy(new_data, arr.data, (size_t)arr.length * sizeof(int32_t));
    return (IntArray){arr.length, new_data};
}

StringArray __clone_StringArray(StringArray arr)
{
    if (!arr.data || arr.length <= 0)
        return (StringArray){0, NULL};

    String *new_data = (String *)malloc((size_t)arr.length * sizeof(String));
    if (!new_data)
        mml_sys_oom_abort();

    for (int32_t i = 0; i < arr.length; i++)
    {
        new_data[i] = __clone_String(arr.data[i]);
    }
    return (StringArray){arr.length, new_data};
}

FloatArray __clone_FloatArray(FloatArray arr)
{
    if (!arr.data || arr.length <= 0)
        return (FloatArray){0, NULL};

    float *new_data = (float *)malloc((size_t)arr.length * sizeof(float));
    if (!new_data)
        mml_sys_oom_abort();

    memcpy(new_data, arr.data, (size_t)arr.length * sizeof(float));
    return (FloatArray){arr.length, new_data};
}

DoubleArray __clone_DoubleArray(DoubleArray arr)
{
    if (!arr.data || arr.length <= 0)
        return (DoubleArray){0, NULL};

    DoubleArray copy = ar_double_new(arr.length);
    memcpy(copy.data, arr.data, (size_t)arr.length * sizeof(double));
    return copy;
}
