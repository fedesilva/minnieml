; ModuleID = 'Sieve_opt.bc'
source_filename = "llvm-link"
target datalayout = "e-m:o-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-n32:64-S128-Fn32"
target triple = "arm64-apple-macosx26.0.0"

%struct.Array = type { i32, ptr }
%struct.__closure_env_0 = type { i32 }
%struct.__closure_env_2 = type { { ptr, ptr } }
%struct.BufferImpl = type { i64, i64, ptr, i32 }
%struct.iovec = type { ptr, i64 }

@str.0 = private constant [43 x i8] c"Usage: sieve [limit between 2 and 10000000]", align 1
@str.1 = private constant [14 x i8] c"Primes found: ", align 1
@.str.1 = private unnamed_addr constant [2 x i8] c"\0A\00", align 1
@.str.3 = private unnamed_addr constant [36 x i8] c"substring: negative index or length\00", align 1
@.str.18 = private unnamed_addr constant [25 x i8] c"str_to_int: empty string\00", align 1
@.str.19 = private unnamed_addr constant [33 x i8] c"str_to_int: no digits after sign\00", align 1
@.str.20 = private unnamed_addr constant [32 x i8] c"str_to_int: non-digit character\00", align 1
@.str.21 = private unnamed_addr constant [33 x i8] c"str_to_int: integer out of range\00", align 1
@.str.23 = private unnamed_addr constant [17 x i8] c"division by zero\00", align 1
@.str.24 = private unnamed_addr constant [29 x i8] c"division result out of range\00", align 1
@.str.26 = private unnamed_addr constant [22 x i8] c"negative array length\00", align 1
@.str.27 = private unnamed_addr constant [31 x i8] c"array allocation size overflow\00", align 1
@__stderrp = external global ptr, align 8
@.str.30 = private unnamed_addr constant [8 x i8] c"panic: \00", align 1
@.str.31 = private unnamed_addr constant [14 x i8] c"out of memory\00", align 1
@stdout_buffer = internal global ptr null, align 8
@.str.32 = private unnamed_addr constant [27 x i8] c"length exceeds Int32 range\00", align 1
@.str.33 = private unnamed_addr constant [44 x i8] c"Array index out of bounds: %d (length: %d)\0A\00", align 1

define internal i32 @sieve_main(%struct.Array %0) #0 {
entry:
  %1 = call i32 @sieve_length__instance_18(%struct.Array %0)
  %2 = icmp sgt i32 %1, 0
  br i1 %2, label %then3, label %else4

then3:                                            ; preds = %entry
  %3 = call %struct.Array @sieve_array_get__instance_15(%struct.Array %0, i32 0)
  %4 = call i32 @sieve__anon_146(%struct.Array %3)
  br label %merge5

else4:                                            ; preds = %entry
  br label %merge5

merge5:                                           ; preds = %else4, %then3
  %5 = phi i32 [ %4, %then3 ], [ 10000000, %else4 ]
  %6 = icmp sgt i32 %1, 1
  %7 = alloca %struct.__closure_env_0, align 8
  %8 = getelementptr %struct.__closure_env_0, ptr %7, i32 0, i32 0
  store i32 %5, ptr %8, align 4, !tbaa !5
  %9 = insertvalue { ptr, ptr } undef, ptr @sieve__anon_65, 0
  %10 = insertvalue { ptr, ptr } %9, ptr %7, 1
  %11 = call i1 @sieve_op.or.2(i1 %6, { ptr, ptr } %10)
  %12 = alloca %struct.__closure_env_0, align 8
  %13 = getelementptr %struct.__closure_env_0, ptr %12, i32 0, i32 0
  store i32 %5, ptr %13, align 4, !tbaa !9
  %14 = insertvalue { ptr, ptr } undef, ptr @sieve__anon_66, 0
  %15 = insertvalue { ptr, ptr } %14, ptr %12, 1
  %16 = call i1 @sieve_op.or.2(i1 %11, { ptr, ptr } %15)
  br i1 %16, label %then20, label %else21

then20:                                           ; preds = %merge5
  %17 = getelementptr [43 x i8], ptr @str.0, i64 0, i64 0
  %18 = insertvalue %struct.Array undef, i32 43, 0
  %19 = insertvalue %struct.Array %18, ptr %17, 1
  call void @sieve__anon_149(%struct.Array %19)
  br label %merge22

else21:                                           ; preds = %merge5
  %20 = call i32 @sieve_run_sieve(i32 %5)
  %21 = getelementptr [14 x i8], ptr @str.1, i64 0, i64 0
  %22 = insertvalue %struct.Array undef, i32 14, 0
  %23 = insertvalue %struct.Array %22, ptr %21, 1
  %24 = call %struct.Array @sieve__anon_150(i32 %20)
  %25 = call %struct.Array @sieve_op.plus_plus.2(%struct.Array %23, %struct.Array %24)
  call void @sieve__anon_151(%struct.Array %24)
  call void @sieve__anon_149(%struct.Array %25)
  call void @sieve__anon_151(%struct.Array %25)
  br label %merge22

merge22:                                          ; preds = %else21, %then20
  %26 = phi i32 [ 1, %then20 ], [ 0, %else21 ]
  ret i32 %26
}

; Function Attrs: inlinehint
define internal i32 @sieve_length__instance_18(%struct.Array %0) #1 {
entry:
  %length = extractvalue %struct.Array %0, 0
  ret i32 %length
}

; Function Attrs: inlinehint
define internal %struct.Array @sieve_array_get__instance_15(%struct.Array %0, i32 %1) #1 {
entry:
  %length = extractvalue %struct.Array %0, 0
  %source = extractvalue %struct.Array %0, 1
  call void @__mml_array_check(i32 %length, i32 %1)
  %slot = getelementptr inbounds %struct.Array, ptr %source, i32 %1
  %old = load %struct.Array, ptr %slot, align 8
  ret %struct.Array %old
}

; Function Attrs: inlinehint
define internal i32 @sieve__anon_146(%struct.Array %0) #1 {
entry:
  %1 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %1, align 8
  store %struct.Array %0, ptr %1, align 8
  %2 = load [2 x i64], ptr %1, align 1
  %3 = call i32 @str_to_int([2 x i64] %2)
  ret i32 %3
}

define internal i1 @sieve__anon_65(ptr align 4 dereferenceable(4) %0) #0 {
entry:
  %1 = getelementptr %struct.__closure_env_0, ptr %0, i32 0, i32 0
  %2 = load i32, ptr %1, align 4, !tbaa !5
  %3 = icmp slt i32 %2, 2
  ret i1 %3
}

define internal i1 @sieve_op.or.2(i1 %0, { ptr, ptr } %1) #0 {
entry:
  %2 = icmp ne i1 %0, false
  br i1 %2, label %then2, label %else3

then2:                                            ; preds = %entry
  br label %merge4

else3:                                            ; preds = %entry
  %3 = extractvalue { ptr, ptr } %1, 0
  %4 = extractvalue { ptr, ptr } %1, 1
  %5 = call i1 %3(ptr %4)
  br label %merge4

merge4:                                           ; preds = %else3, %then2
  %6 = phi i1 [ true, %then2 ], [ %5, %else3 ]
  ret i1 %6
}

define internal i1 @sieve__anon_66(ptr align 4 dereferenceable(4) %0) #0 {
entry:
  %1 = getelementptr %struct.__closure_env_0, ptr %0, i32 0, i32 0
  %2 = load i32, ptr %1, align 4, !tbaa !9
  %3 = icmp sgt i32 %2, 10000000
  ret i1 %3
}

; Function Attrs: inlinehint
define internal void @sieve__anon_149(%struct.Array %0) #1 {
entry:
  %1 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %1, align 8
  store %struct.Array %0, ptr %1, align 8
  %2 = load [2 x i64], ptr %1, align 1
  call void @println([2 x i64] %2)
  ret void
}

define internal i32 @sieve_run_sieve(i32 %0) #0 {
entry:
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = add i32 %0, 1
  store i32 %5, ptr %3, align 4
  store i32 2, ptr %4, align 4
  %6 = load i32, ptr %4, align 4
  %7 = icmp eq i32 %6, 0
  br i1 %7, label %8, label %9

8:                                                ; preds = %entry
  call void @mml_panic(ptr noundef @.str.23)
  br label %9

9:                                                ; preds = %8, %entry
  %10 = load i32, ptr %3, align 4
  %11 = icmp eq i32 %10, -2147483648
  br i1 %11, label %12, label %__mml_int_divide.exit

12:                                               ; preds = %9
  %13 = load i32, ptr %4, align 4
  %14 = icmp eq i32 %13, -1
  br i1 %14, label %15, label %__mml_int_divide.exit

15:                                               ; preds = %12
  call void @mml_panic(ptr noundef @.str.24)
  br label %__mml_int_divide.exit

__mml_int_divide.exit:                            ; preds = %9, %12, %15
  %16 = load i32, ptr %3, align 4
  %17 = load i32, ptr %4, align 4
  %18 = sdiv i32 %16, %17
  %19 = call %struct.Array @sieve_array_new__instance_31(i32 %18, { ptr, ptr } { ptr @sieve__anon_75, ptr null })
  call void @sieve_init_sieve(%struct.Array %19, i32 0, i32 %18)
  call void @sieve_array_set__instance_27(%struct.Array %19, i32 0, i32 0)
  store i32 %0, ptr %1, align 4
  store i32 2, ptr %2, align 4
  %20 = load i32, ptr %2, align 4
  %21 = icmp eq i32 %20, 0
  br i1 %21, label %22, label %23

22:                                               ; preds = %__mml_int_divide.exit
  call void @mml_panic(ptr noundef @.str.23)
  br label %23

23:                                               ; preds = %22, %__mml_int_divide.exit
  %24 = load i32, ptr %1, align 4
  %25 = icmp eq i32 %24, -2147483648
  br i1 %25, label %26, label %__mml_int_divide.exit1

26:                                               ; preds = %23
  %27 = load i32, ptr %2, align 4
  %28 = icmp eq i32 %27, -1
  br i1 %28, label %29, label %__mml_int_divide.exit1

29:                                               ; preds = %26
  call void @mml_panic(ptr noundef @.str.24)
  br label %__mml_int_divide.exit1

__mml_int_divide.exit1:                           ; preds = %23, %26, %29
  %30 = load i32, ptr %1, align 4
  %31 = load i32, ptr %2, align 4
  %32 = sdiv i32 %30, %31
  %33 = call i32 @sieve_isqrt(i32 %0, i32 %32)
  call void @sieve_sieve_loop(%struct.Array %19, i32 3, i32 %33, i32 %18)
  %34 = call i32 @sieve_count_primes(%struct.Array %19, i32 %18)
  call void @sieve___free_Array_AN22_007300740064006c00690062003a003a0074007900700065006400650066003a003a0049006e007400330032(%struct.Array %19)
  ret i32 %34
}

; Function Attrs: inlinehint
define internal %struct.Array @sieve__anon_150(i32 %0) #1 {
entry:
  %1 = call [2 x i64] @int_to_str(i32 %0)
  %2 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %2, align 8
  store [2 x i64] %1, ptr %2, align 1
  %3 = load %struct.Array, ptr %2, align 8
  ret %struct.Array %3
}

define internal %struct.Array @sieve_op.plus_plus.2(%struct.Array %0, %struct.Array %1) #0 {
entry:
  %2 = call %struct.Array @sieve__anon_145(%struct.Array %0, %struct.Array %1)
  ret %struct.Array %2
}

; Function Attrs: inlinehint
define internal void @sieve__anon_151(%struct.Array %0) #1 {
entry:
  %1 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %1, align 8
  store %struct.Array %0, ptr %1, align 8
  %2 = load [2 x i64], ptr %1, align 1
  call void @__free_String([2 x i64] %2)
  ret void
}

; Function Attrs: inlinehint
define internal %struct.Array @sieve__anon_145(%struct.Array %0, %struct.Array %1) #1 {
entry:
  %2 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %2, align 8
  store %struct.Array %0, ptr %2, align 8
  %3 = load [2 x i64], ptr %2, align 1
  %4 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %4, align 8
  store %struct.Array %1, ptr %4, align 8
  %5 = load [2 x i64], ptr %4, align 1
  %6 = call [2 x i64] @concat([2 x i64] %3, [2 x i64] %5)
  %7 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %7, align 8
  store [2 x i64] %6, ptr %7, align 1
  %8 = load %struct.Array, ptr %7, align 8
  ret %struct.Array %8
}

define internal i32 @sieve__anon_75(ptr %0) #0 {
entry:
  ret i32 0
}

define internal %struct.Array @sieve_array_new__instance_31(i32 %0, { ptr, ptr } %1) #0 {
entry:
  %2 = alloca %struct.__closure_env_2, align 8
  %3 = getelementptr %struct.__closure_env_2, ptr %2, i32 0, i32 0
  store { ptr, ptr } %1, ptr %3, align 8, !tbaa !11
  %4 = insertvalue { ptr, ptr } undef, ptr @sieve__anon_136, 0
  %5 = insertvalue { ptr, ptr } %4, ptr %2, 1
  %6 = call %struct.Array @sieve_array_init__instance_34(i32 %0, { ptr, ptr } %5)
  ret %struct.Array %6
}

define internal void @sieve_init_sieve(%struct.Array %0, i32 %1, i32 %2) #0 {
entry:
  br label %loop.header

loop.header:                                      ; preds = %tailrec.then.7, %entry
  %3 = phi %struct.Array [ %0, %entry ], [ %3, %tailrec.then.7 ]
  %4 = phi i32 [ %1, %entry ], [ %7, %tailrec.then.7 ]
  %5 = phi i32 [ %2, %entry ], [ %5, %tailrec.then.7 ]
  %6 = icmp slt i32 %4, %5
  br i1 %6, label %tailrec.then.7, label %tailrec.else.7

tailrec.then.7:                                   ; preds = %loop.header
  call void @sieve_array_unsafe_set__instance_20(%struct.Array %3, i32 %4, i32 1)
  %7 = add i32 %4, 1
  br label %loop.header

tailrec.else.7:                                   ; preds = %loop.header
  ret void
}

; Function Attrs: inlinehint
define internal void @sieve_array_set__instance_27(%struct.Array %0, i32 %1, i32 %2) #1 {
entry:
  %length = extractvalue %struct.Array %0, 0
  %source = extractvalue %struct.Array %0, 1
  call void @__mml_array_check(i32 %length, i32 %1)
  %slot = getelementptr inbounds i32, ptr %source, i32 %1
  store i32 %2, ptr %slot, align 4
  ret void
}

define internal i32 @sieve_isqrt(i32 %0, i32 %1) #0 {
entry:
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  br label %loop.header

loop.header:                                      ; preds = %tailrec.then.8, %entry
  %6 = phi i32 [ %0, %entry ], [ %6, %tailrec.then.8 ]
  %7 = phi i32 [ %1, %entry ], [ %34, %tailrec.then.8 ]
  store i32 %6, ptr %4, align 4
  store i32 %7, ptr %5, align 4
  %8 = load i32, ptr %5, align 4
  %9 = icmp eq i32 %8, 0
  br i1 %9, label %10, label %11

10:                                               ; preds = %loop.header
  call void @mml_panic(ptr noundef @.str.23)
  br label %11

11:                                               ; preds = %10, %loop.header
  %12 = load i32, ptr %4, align 4
  %13 = icmp eq i32 %12, -2147483648
  br i1 %13, label %14, label %__mml_int_divide.exit

14:                                               ; preds = %11
  %15 = load i32, ptr %5, align 4
  %16 = icmp eq i32 %15, -1
  br i1 %16, label %17, label %__mml_int_divide.exit

17:                                               ; preds = %14
  call void @mml_panic(ptr noundef @.str.24)
  br label %__mml_int_divide.exit

__mml_int_divide.exit:                            ; preds = %11, %14, %17
  %18 = load i32, ptr %4, align 4
  %19 = load i32, ptr %5, align 4
  %20 = sdiv i32 %18, %19
  %21 = add i32 %7, %20
  store i32 %21, ptr %2, align 4
  store i32 2, ptr %3, align 4
  %22 = load i32, ptr %3, align 4
  %23 = icmp eq i32 %22, 0
  br i1 %23, label %24, label %25

24:                                               ; preds = %__mml_int_divide.exit
  call void @mml_panic(ptr noundef @.str.23)
  br label %25

25:                                               ; preds = %24, %__mml_int_divide.exit
  %26 = load i32, ptr %2, align 4
  %27 = icmp eq i32 %26, -2147483648
  br i1 %27, label %28, label %__mml_int_divide.exit1

28:                                               ; preds = %25
  %29 = load i32, ptr %3, align 4
  %30 = icmp eq i32 %29, -1
  br i1 %30, label %31, label %__mml_int_divide.exit1

31:                                               ; preds = %28
  call void @mml_panic(ptr noundef @.str.24)
  br label %__mml_int_divide.exit1

__mml_int_divide.exit1:                           ; preds = %25, %28, %31
  %32 = load i32, ptr %2, align 4
  %33 = load i32, ptr %3, align 4
  %34 = sdiv i32 %32, %33
  %35 = icmp slt i32 %34, %7
  br i1 %35, label %tailrec.then.8, label %tailrec.else.8

tailrec.then.8:                                   ; preds = %__mml_int_divide.exit1
  br label %loop.header

tailrec.else.8:                                   ; preds = %__mml_int_divide.exit1
  ret i32 %7
}

define internal void @sieve_sieve_loop(%struct.Array %0, i32 %1, i32 %2, i32 %3) #0 {
entry:
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  %9 = alloca i32, align 4
  br label %loop.header

loop.header:                                      ; preds = %__mml_int_divide.exit2, %entry
  %10 = phi %struct.Array [ %0, %entry ], [ %10, %__mml_int_divide.exit2 ]
  %11 = phi i32 [ %1, %entry ], [ %59, %__mml_int_divide.exit2 ]
  %12 = phi i32 [ %2, %entry ], [ %12, %__mml_int_divide.exit2 ]
  %13 = phi i32 [ %3, %entry ], [ %13, %__mml_int_divide.exit2 ]
  %14 = icmp sle i32 %11, %12
  br i1 %14, label %tailrec.then.9, label %tailrec.else.9

tailrec.then.9:                                   ; preds = %loop.header
  store i32 %11, ptr %8, align 4
  store i32 2, ptr %9, align 4
  %15 = load i32, ptr %9, align 4
  %16 = icmp eq i32 %15, 0
  br i1 %16, label %17, label %18

17:                                               ; preds = %tailrec.then.9
  call void @mml_panic(ptr noundef @.str.23)
  br label %18

18:                                               ; preds = %17, %tailrec.then.9
  %19 = load i32, ptr %8, align 4
  %20 = icmp eq i32 %19, -2147483648
  br i1 %20, label %21, label %__mml_int_divide.exit

21:                                               ; preds = %18
  %22 = load i32, ptr %9, align 4
  %23 = icmp eq i32 %22, -1
  br i1 %23, label %24, label %__mml_int_divide.exit

24:                                               ; preds = %21
  call void @mml_panic(ptr noundef @.str.24)
  br label %__mml_int_divide.exit

__mml_int_divide.exit:                            ; preds = %18, %21, %24
  %25 = load i32, ptr %8, align 4
  %26 = load i32, ptr %9, align 4
  %27 = sdiv i32 %25, %26
  store i32 %12, ptr %6, align 4
  store i32 2, ptr %7, align 4
  %28 = load i32, ptr %7, align 4
  %29 = icmp eq i32 %28, 0
  br i1 %29, label %30, label %31

30:                                               ; preds = %__mml_int_divide.exit
  call void @mml_panic(ptr noundef @.str.23)
  br label %31

31:                                               ; preds = %30, %__mml_int_divide.exit
  %32 = load i32, ptr %6, align 4
  %33 = icmp eq i32 %32, -2147483648
  br i1 %33, label %34, label %__mml_int_divide.exit1

34:                                               ; preds = %31
  %35 = load i32, ptr %7, align 4
  %36 = icmp eq i32 %35, -1
  br i1 %36, label %37, label %__mml_int_divide.exit1

37:                                               ; preds = %34
  call void @mml_panic(ptr noundef @.str.24)
  br label %__mml_int_divide.exit1

__mml_int_divide.exit1:                           ; preds = %31, %34, %37
  %38 = load i32, ptr %6, align 4
  %39 = load i32, ptr %7, align 4
  %40 = sdiv i32 %38, %39
  %41 = call i32 @sieve_find_next_prime(%struct.Array %10, i32 %27, i32 %40)
  %42 = icmp ne i32 %41, 0
  br i1 %42, label %tailrec.then.14, label %tailrec.else.14

tailrec.then.14:                                  ; preds = %__mml_int_divide.exit1
  %43 = mul i32 %41, 2
  %44 = add i32 %43, 1
  %45 = mul i32 %44, %44
  store i32 %45, ptr %4, align 4
  store i32 2, ptr %5, align 4
  %46 = load i32, ptr %5, align 4
  %47 = icmp eq i32 %46, 0
  br i1 %47, label %48, label %49

48:                                               ; preds = %tailrec.then.14
  call void @mml_panic(ptr noundef @.str.23)
  br label %49

49:                                               ; preds = %48, %tailrec.then.14
  %50 = load i32, ptr %4, align 4
  %51 = icmp eq i32 %50, -2147483648
  br i1 %51, label %52, label %__mml_int_divide.exit2

52:                                               ; preds = %49
  %53 = load i32, ptr %5, align 4
  %54 = icmp eq i32 %53, -1
  br i1 %54, label %55, label %__mml_int_divide.exit2

55:                                               ; preds = %52
  call void @mml_panic(ptr noundef @.str.24)
  br label %__mml_int_divide.exit2

__mml_int_divide.exit2:                           ; preds = %49, %52, %55
  %56 = load i32, ptr %4, align 4
  %57 = load i32, ptr %5, align 4
  %58 = sdiv i32 %56, %57
  call void @sieve_clear_multiples(%struct.Array %10, i32 %44, i32 %58, i32 %13)
  %59 = add i32 %44, 2
  br label %loop.header

tailrec.else.14:                                  ; preds = %__mml_int_divide.exit1
  ret void

tailrec.else.9:                                   ; preds = %loop.header
  ret void
}

define internal i32 @sieve_count_primes(%struct.Array %0, i32 %1) #0 {
entry:
  %2 = call i32 @sieve_count_loop_72(%struct.Array %0, i32 0, i32 %1, i32 1)
  ret i32 %2
}

define internal void @sieve___free_Array_AN22_007300740064006c00690062003a003a0074007900700065006400650066003a003a0049006e007400330032(%struct.Array %0) #0 {
entry:
  %length = extractvalue %struct.Array %0, 0
  %source = extractvalue %struct.Array %0, 1
  call void @mml_free_raw(ptr %source)
  ret void
}

define internal i32 @sieve_count_loop_72(%struct.Array %0, i32 %1, i32 %2, i32 %3) #0 {
entry:
  br label %loop.header

loop.header:                                      ; preds = %tailrec.then.9, %entry
  %4 = phi %struct.Array [ %0, %entry ], [ %4, %tailrec.then.9 ]
  %5 = phi i32 [ %1, %entry ], [ %10, %tailrec.then.9 ]
  %6 = phi i32 [ %2, %entry ], [ %6, %tailrec.then.9 ]
  %7 = phi i32 [ %3, %entry ], [ %11, %tailrec.then.9 ]
  %8 = icmp slt i32 %5, %6
  br i1 %8, label %tailrec.then.9, label %tailrec.else.9

tailrec.then.9:                                   ; preds = %loop.header
  %9 = call i32 @sieve_array_unsafe_get__instance_24(%struct.Array %4, i32 %5)
  %10 = add i32 %5, 1
  %11 = add i32 %7, %9
  br label %loop.header

tailrec.else.9:                                   ; preds = %loop.header
  ret i32 %7
}

; Function Attrs: inlinehint
define internal i32 @sieve_array_unsafe_get__instance_24(%struct.Array %0, i32 %1) #1 {
entry:
  %length = extractvalue %struct.Array %0, 0
  %source = extractvalue %struct.Array %0, 1
  %slot = getelementptr inbounds i32, ptr %source, i32 %1
  %old = load i32, ptr %slot, align 4
  ret i32 %old
}

define internal i32 @sieve_find_next_prime(%struct.Array %0, i32 %1, i32 %2) #0 {
entry:
  br label %loop.header

loop.header:                                      ; preds = %tailrec.else.10, %entry
  %3 = phi %struct.Array [ %0, %entry ], [ %3, %tailrec.else.10 ]
  %4 = phi i32 [ %1, %entry ], [ %9, %tailrec.else.10 ]
  %5 = phi i32 [ %2, %entry ], [ %5, %tailrec.else.10 ]
  %6 = icmp sgt i32 %4, %5
  br i1 %6, label %tailrec.then.7, label %tailrec.else.7

tailrec.then.7:                                   ; preds = %loop.header
  ret i32 0

tailrec.else.7:                                   ; preds = %loop.header
  %7 = call i32 @sieve_array_unsafe_get__instance_24(%struct.Array %3, i32 %4)
  %8 = icmp eq i32 %7, 1
  br i1 %8, label %tailrec.then.10, label %tailrec.else.10

tailrec.then.10:                                  ; preds = %tailrec.else.7
  ret i32 %4

tailrec.else.10:                                  ; preds = %tailrec.else.7
  %9 = add i32 %4, 1
  br label %loop.header
}

define internal void @sieve_clear_multiples(%struct.Array %0, i32 %1, i32 %2, i32 %3) #0 {
entry:
  br label %loop.header

loop.header:                                      ; preds = %tailrec.then.9, %entry
  %4 = phi %struct.Array [ %0, %entry ], [ %4, %tailrec.then.9 ]
  %5 = phi i32 [ %1, %entry ], [ %5, %tailrec.then.9 ]
  %6 = phi i32 [ %2, %entry ], [ %9, %tailrec.then.9 ]
  %7 = phi i32 [ %3, %entry ], [ %7, %tailrec.then.9 ]
  %8 = icmp slt i32 %6, %7
  br i1 %8, label %tailrec.then.9, label %tailrec.else.9

tailrec.then.9:                                   ; preds = %loop.header
  call void @sieve_array_unsafe_set__instance_20(%struct.Array %4, i32 %6, i32 0)
  %9 = add i32 %6, %5
  br label %loop.header

tailrec.else.9:                                   ; preds = %loop.header
  ret void
}

; Function Attrs: inlinehint
define internal void @sieve_array_unsafe_set__instance_20(%struct.Array %0, i32 %1, i32 %2) #1 {
entry:
  %length = extractvalue %struct.Array %0, 0
  %source = extractvalue %struct.Array %0, 1
  %slot = getelementptr inbounds i32, ptr %source, i32 %1
  store i32 %2, ptr %slot, align 4
  ret void
}

define internal i32 @sieve__anon_136(i32 %0, ptr align 8 dereferenceable(16) %1) #0 {
entry:
  %2 = getelementptr %struct.__closure_env_2, ptr %1, i32 0, i32 0
  %3 = load { ptr, ptr }, ptr %2, align 8, !tbaa !11
  %4 = extractvalue { ptr, ptr } %3, 0
  %5 = extractvalue { ptr, ptr } %3, 1
  %6 = call i32 %4(ptr %5)
  ret i32 %6
}

; Function Attrs: inlinehint
define internal %struct.Array @sieve_array_init__instance_34(i32 %0, { ptr, ptr } %1) #1 {
entry:
  %data = call noalias ptr @__mml_array_allocate(i32 %0, i64 4, i64 4)
  %header = insertvalue %struct.Array undef, i32 %0, 0
  %array = insertvalue %struct.Array %header, ptr %data, 1
  %2 = extractvalue { ptr, ptr } %1, 0
  %3 = extractvalue { ptr, ptr } %1, 1
  %empty = icmp eq i32 %0, 0
  br i1 %empty, label %done, label %visit

visit:                                            ; preds = %advance, %entry
  %i = phi i32 [ 0, %entry ], [ %next, %advance ]
  %4 = call i32 %2(i32 %i, ptr %3)
  %dst = getelementptr inbounds i32, ptr %data, i32 %i
  store i32 %4, ptr %dst, align 4
  br label %advance

advance:                                          ; preds = %visit
  %next = add nuw nsw i32 %i, 1
  %more = icmp ult i32 %next, %0
  br i1 %more, label %visit, label %done

done:                                             ; preds = %advance, %entry
  ret %struct.Array %array
}

define i32 @main(i32 %0, ptr %1) #0 {
entry:
  %2 = call %struct.Array @sieve__anon_156(i32 %0, ptr %1)
  %3 = call i32 @sieve_main(%struct.Array %2)
  call void @mml_sys_flush()
  call void @sieve___free_Array_AN23_007300740064006c00690062003a003a0074007900700065006400650066003a003a0053007400720069006e0067(%struct.Array %2)
  ret i32 %3
}

; Function Attrs: inlinehint
define internal %struct.Array @sieve__anon_156(i32 %0, ptr %1) #1 {
entry:
  %2 = call [2 x i64] @mml_args_to_array(i32 %0, ptr %1)
  %3 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %3, align 8
  store [2 x i64] %2, ptr %3, align 1
  %4 = load %struct.Array, ptr %3, align 8
  ret %struct.Array %4
}

define internal void @sieve___free_Array_AN23_007300740064006c00690062003a003a0074007900700065006400650066003a003a0053007400720069006e0067(%struct.Array %0) #0 {
entry:
  %length = extractvalue %struct.Array %0, 0
  %source = extractvalue %struct.Array %0, 1
  %empty = icmp eq i32 %length, 0
  br i1 %empty, label %done, label %visit

visit:                                            ; preds = %advance, %entry
  %i = phi i32 [ 0, %entry ], [ %next, %advance ]
  %slot = getelementptr inbounds %struct.Array, ptr %source, i32 %i
  %old = load %struct.Array, ptr %slot, align 8
  call void @sieve__anon_151(%struct.Array %old)
  br label %advance

advance:                                          ; preds = %visit
  %next = add nuw nsw i32 %i, 1
  %more = icmp ult i32 %next, %length
  br i1 %more, label %visit, label %done

done:                                             ; preds = %advance, %entry
  call void @mml_free_raw(ptr %source)
  ret void
}

; Function Attrs: allocsize(0)
declare ptr @malloc(i64 noundef) #2

; Function Attrs: noinline nounwind optnone ssp uwtable(sync)
define internal void @mml_sys_oom_abort() #3 {
  call void @mml_panic(ptr noundef @.str.31)
  ret void
}

; Function Attrs: noinline nounwind optnone ssp uwtable(sync)
define internal void @mml_panic(ptr noundef %0) #3 {
  %2 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8
  %3 = call i64 @"\01_write"(i32 noundef 2, ptr noundef @.str.30, i64 noundef 7)
  %4 = load ptr, ptr %2, align 8
  %5 = load ptr, ptr %2, align 8
  %6 = call i64 @strlen(ptr noundef %5) #14
  %7 = call i64 @"\01_write"(i32 noundef 2, ptr noundef %4, i64 noundef %6)
  %8 = call i64 @"\01_write"(i32 noundef 2, ptr noundef @.str.1, i64 noundef 1)
  call void @abort() #15
  unreachable
}

declare i64 @"\01_write"(i32 noundef, ptr noundef, i64 noundef) #4

; Function Attrs: nounwind
declare i64 @strlen(ptr noundef) #5

; Function Attrs: cold noreturn nounwind
declare void @abort() #6

; Function Attrs: noinline nounwind optnone ssp uwtable(sync)
define internal ptr @mkBuffer() #3 {
  %1 = alloca ptr, align 8
  %2 = call ptr @malloc(i64 noundef 32) #16
  store ptr %2, ptr %1, align 8
  %3 = load ptr, ptr %1, align 8
  %4 = icmp ne ptr %3, null
  br i1 %4, label %6, label %5

5:                                                ; preds = %0
  call void @mml_sys_oom_abort()
  br label %6

6:                                                ; preds = %5, %0
  %7 = load ptr, ptr %1, align 8
  %8 = getelementptr inbounds nuw %struct.BufferImpl, ptr %7, i32 0, i32 0
  store i64 8192, ptr %8, align 8
  %9 = load ptr, ptr %1, align 8
  %10 = getelementptr inbounds nuw %struct.BufferImpl, ptr %9, i32 0, i32 1
  store i64 0, ptr %10, align 8
  %11 = load ptr, ptr %1, align 8
  %12 = getelementptr inbounds nuw %struct.BufferImpl, ptr %11, i32 0, i32 3
  store i32 1, ptr %12, align 8
  %13 = load ptr, ptr %1, align 8
  %14 = getelementptr inbounds nuw %struct.BufferImpl, ptr %13, i32 0, i32 0
  %15 = load i64, ptr %14, align 8
  %16 = call ptr @malloc(i64 noundef %15) #16
  %17 = load ptr, ptr %1, align 8
  %18 = getelementptr inbounds nuw %struct.BufferImpl, ptr %17, i32 0, i32 2
  store ptr %16, ptr %18, align 8
  %19 = load ptr, ptr %1, align 8
  %20 = getelementptr inbounds nuw %struct.BufferImpl, ptr %19, i32 0, i32 2
  %21 = load ptr, ptr %20, align 8
  %22 = icmp ne ptr %21, null
  br i1 %22, label %24, label %23

23:                                               ; preds = %6
  call void @mml_sys_oom_abort()
  br label %24

24:                                               ; preds = %23, %6
  %25 = load ptr, ptr %1, align 8
  ret ptr %25
}

; Function Attrs: noinline nounwind optnone ssp uwtable(sync)
define internal void @flush(ptr noundef %0) #3 {
  %2 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8
  %3 = load ptr, ptr %2, align 8
  %4 = icmp ne ptr %3, null
  br i1 %4, label %5, label %28

5:                                                ; preds = %1
  %6 = load ptr, ptr %2, align 8
  %7 = getelementptr inbounds nuw %struct.BufferImpl, ptr %6, i32 0, i32 2
  %8 = load ptr, ptr %7, align 8
  %9 = icmp ne ptr %8, null
  br i1 %9, label %10, label %28

10:                                               ; preds = %5
  %11 = load ptr, ptr %2, align 8
  %12 = getelementptr inbounds nuw %struct.BufferImpl, ptr %11, i32 0, i32 1
  %13 = load i64, ptr %12, align 8
  %14 = icmp ugt i64 %13, 0
  br i1 %14, label %15, label %28

15:                                               ; preds = %10
  %16 = load ptr, ptr %2, align 8
  %17 = getelementptr inbounds nuw %struct.BufferImpl, ptr %16, i32 0, i32 3
  %18 = load i32, ptr %17, align 8
  %19 = load ptr, ptr %2, align 8
  %20 = getelementptr inbounds nuw %struct.BufferImpl, ptr %19, i32 0, i32 2
  %21 = load ptr, ptr %20, align 8
  %22 = load ptr, ptr %2, align 8
  %23 = getelementptr inbounds nuw %struct.BufferImpl, ptr %22, i32 0, i32 1
  %24 = load i64, ptr %23, align 8
  %25 = call i64 @"\01_write"(i32 noundef %18, ptr noundef %21, i64 noundef %24)
  %26 = load ptr, ptr %2, align 8
  %27 = getelementptr inbounds nuw %struct.BufferImpl, ptr %26, i32 0, i32 1
  store i64 0, ptr %27, align 8
  br label %28

28:                                               ; preds = %15, %10, %5, %1
  ret void
}

; Function Attrs: noinline nounwind optnone ssp uwtable(sync)
define internal void @mml_sys_flush() #3 {
  %1 = alloca ptr, align 8
  %2 = call ptr @get_stdout_buffer()
  store ptr %2, ptr %1, align 8
  %3 = load ptr, ptr %1, align 8
  %4 = icmp ne ptr %3, null
  br i1 %4, label %5, label %7

5:                                                ; preds = %0
  %6 = load ptr, ptr %1, align 8
  call void @flush(ptr noundef %6)
  br label %7

7:                                                ; preds = %5, %0
  ret void
}

; Function Attrs: noinline nounwind optnone ssp uwtable(sync)
define internal ptr @get_stdout_buffer() #3 {
  %1 = load ptr, ptr @stdout_buffer, align 8
  %2 = icmp ne ptr %1, null
  br i1 %2, label %5, label %3

3:                                                ; preds = %0
  %4 = call ptr @mkBuffer()
  store ptr %4, ptr @stdout_buffer, align 8
  br label %5

5:                                                ; preds = %3, %0
  %6 = load ptr, ptr @stdout_buffer, align 8
  ret ptr %6
}

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.objectsize.i64.p0(ptr, i1 immarg, i1 immarg, i1 immarg) #7

; Function Attrs: nounwind
declare ptr @__memcpy_chk(ptr noundef, ptr noundef, i64 noundef, i64 noundef) #5

; Function Attrs: noinline nounwind optnone ssp uwtable(sync)
define internal i32 @checked_length(i64 noundef %0) #3 {
  %2 = alloca i64, align 8
  store i64 %0, ptr %2, align 8
  %3 = load i64, ptr %2, align 8
  %4 = icmp ugt i64 %3, 2147483647
  br i1 %4, label %5, label %6

5:                                                ; preds = %1
  call void @mml_panic(ptr noundef @.str.32)
  br label %6

6:                                                ; preds = %5, %1
  %7 = load i64, ptr %2, align 8
  %8 = trunc i64 %7 to i32
  ret i32 %8
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #8

declare void @free(ptr noundef) #4

; Function Attrs: noinline nounwind optnone ssp uwtable(sync)
define internal void @println([2 x i64] %0) #3 {
  %2 = alloca ptr, align 8
  %3 = alloca ptr, align 8
  %4 = alloca i64, align 8
  %5 = alloca i64, align 8
  %6 = alloca i64, align 8
  %7 = alloca ptr, align 8
  %8 = alloca ptr, align 8
  %9 = alloca i64, align 8
  %10 = alloca i64, align 8
  %11 = alloca i64, align 8
  %12 = alloca %struct.Array, align 8
  %13 = alloca ptr, align 8
  %14 = alloca %struct.Array, align 8
  %15 = alloca ptr, align 8
  %16 = alloca %struct.Array, align 8
  %17 = alloca ptr, align 8
  %18 = alloca [2 x %struct.iovec], align 8
  store [2 x i64] %0, ptr %16, align 8
  %19 = call ptr @get_stdout_buffer()
  store ptr %19, ptr %17, align 8
  %20 = load ptr, ptr %17, align 8
  %21 = icmp ne ptr %20, null
  br i1 %21, label %22, label %163

22:                                               ; preds = %1
  %23 = load ptr, ptr %17, align 8
  %24 = load [2 x i64], ptr %16, align 8
  store [2 x i64] %24, ptr %14, align 8
  store ptr %23, ptr %15, align 8
  %25 = load ptr, ptr %15, align 8
  %26 = load [2 x i64], ptr %14, align 8
  store [2 x i64] %26, ptr %12, align 8
  store ptr %25, ptr %13, align 8
  %27 = load ptr, ptr %13, align 8
  %28 = getelementptr inbounds nuw %struct.Array, ptr %12, i32 0, i32 1
  %29 = load ptr, ptr %28, align 8
  %30 = load i32, ptr %12, align 8
  %31 = sext i32 %30 to i64
  store ptr %27, ptr %7, align 8
  store ptr %29, ptr %8, align 8
  store i64 %31, ptr %9, align 8
  %32 = load ptr, ptr %7, align 8
  %33 = icmp ne ptr %32, null
  br i1 %33, label %34, label %37

34:                                               ; preds = %22
  %35 = load ptr, ptr %8, align 8
  %36 = icmp ne ptr %35, null
  br i1 %36, label %38, label %37

37:                                               ; preds = %34, %22
  br label %96

38:                                               ; preds = %34
  br label %39

39:                                               ; preds = %65, %38
  %40 = load i64, ptr %9, align 8
  %41 = icmp ugt i64 %40, 0
  br i1 %41, label %42, label %96

42:                                               ; preds = %39
  %43 = load ptr, ptr %7, align 8
  %44 = getelementptr inbounds nuw %struct.BufferImpl, ptr %43, i32 0, i32 1
  %45 = load i64, ptr %44, align 8
  %46 = load ptr, ptr %7, align 8
  %47 = load i64, ptr %46, align 8
  %48 = icmp eq i64 %45, %47
  br i1 %48, label %49, label %51

49:                                               ; preds = %42
  %50 = load ptr, ptr %7, align 8
  call void @flush(ptr noundef %50)
  br label %51

51:                                               ; preds = %49, %42
  %52 = load ptr, ptr %7, align 8
  %53 = load i64, ptr %52, align 8
  %54 = load ptr, ptr %7, align 8
  %55 = getelementptr inbounds nuw %struct.BufferImpl, ptr %54, i32 0, i32 1
  %56 = load i64, ptr %55, align 8
  %57 = sub i64 %53, %56
  store i64 %57, ptr %10, align 8
  %58 = load i64, ptr %9, align 8
  %59 = load i64, ptr %10, align 8
  %60 = icmp ult i64 %58, %59
  br i1 %60, label %61, label %63

61:                                               ; preds = %51
  %62 = load i64, ptr %9, align 8
  br label %65

63:                                               ; preds = %51
  %64 = load i64, ptr %10, align 8
  br label %65

65:                                               ; preds = %63, %61
  %66 = phi i64 [ %62, %61 ], [ %64, %63 ]
  store i64 %66, ptr %11, align 8
  %67 = load ptr, ptr %7, align 8
  %68 = getelementptr inbounds nuw %struct.BufferImpl, ptr %67, i32 0, i32 2
  %69 = load ptr, ptr %68, align 8
  %70 = load ptr, ptr %7, align 8
  %71 = getelementptr inbounds nuw %struct.BufferImpl, ptr %70, i32 0, i32 1
  %72 = load i64, ptr %71, align 8
  %73 = getelementptr inbounds nuw i8, ptr %69, i64 %72
  %74 = load ptr, ptr %8, align 8
  %75 = load i64, ptr %11, align 8
  %76 = load ptr, ptr %7, align 8
  %77 = getelementptr inbounds nuw %struct.BufferImpl, ptr %76, i32 0, i32 2
  %78 = load ptr, ptr %77, align 8
  %79 = load ptr, ptr %7, align 8
  %80 = getelementptr inbounds nuw %struct.BufferImpl, ptr %79, i32 0, i32 1
  %81 = load i64, ptr %80, align 8
  %82 = getelementptr inbounds nuw i8, ptr %78, i64 %81
  %83 = call i64 @llvm.objectsize.i64.p0(ptr %82, i1 false, i1 true, i1 false)
  %84 = call ptr @__memcpy_chk(ptr noundef %73, ptr noundef %74, i64 noundef %75, i64 noundef %83) #14
  %85 = load i64, ptr %11, align 8
  %86 = load ptr, ptr %7, align 8
  %87 = getelementptr inbounds nuw %struct.BufferImpl, ptr %86, i32 0, i32 1
  %88 = load i64, ptr %87, align 8
  %89 = add i64 %88, %85
  store i64 %89, ptr %87, align 8
  %90 = load i64, ptr %11, align 8
  %91 = load ptr, ptr %8, align 8
  %92 = getelementptr inbounds nuw i8, ptr %91, i64 %90
  store ptr %92, ptr %8, align 8
  %93 = load i64, ptr %11, align 8
  %94 = load i64, ptr %9, align 8
  %95 = sub i64 %94, %93
  store i64 %95, ptr %9, align 8
  br label %39, !llvm.loop !14

96:                                               ; preds = %39, %37
  %97 = load ptr, ptr %15, align 8
  store ptr %97, ptr %2, align 8
  store ptr @.str.1, ptr %3, align 8
  store i64 1, ptr %4, align 8
  %98 = load ptr, ptr %2, align 8
  %99 = icmp ne ptr %98, null
  br i1 %99, label %100, label %103

100:                                              ; preds = %96
  %101 = load ptr, ptr %3, align 8
  %102 = icmp ne ptr %101, null
  br i1 %102, label %104, label %103

103:                                              ; preds = %100, %96
  br label %162

104:                                              ; preds = %100
  br label %105

105:                                              ; preds = %131, %104
  %106 = load i64, ptr %4, align 8
  %107 = icmp ugt i64 %106, 0
  br i1 %107, label %108, label %162

108:                                              ; preds = %105
  %109 = load ptr, ptr %2, align 8
  %110 = getelementptr inbounds nuw %struct.BufferImpl, ptr %109, i32 0, i32 1
  %111 = load i64, ptr %110, align 8
  %112 = load ptr, ptr %2, align 8
  %113 = load i64, ptr %112, align 8
  %114 = icmp eq i64 %111, %113
  br i1 %114, label %115, label %117

115:                                              ; preds = %108
  %116 = load ptr, ptr %2, align 8
  call void @flush(ptr noundef %116)
  br label %117

117:                                              ; preds = %115, %108
  %118 = load ptr, ptr %2, align 8
  %119 = load i64, ptr %118, align 8
  %120 = load ptr, ptr %2, align 8
  %121 = getelementptr inbounds nuw %struct.BufferImpl, ptr %120, i32 0, i32 1
  %122 = load i64, ptr %121, align 8
  %123 = sub i64 %119, %122
  store i64 %123, ptr %5, align 8
  %124 = load i64, ptr %4, align 8
  %125 = load i64, ptr %5, align 8
  %126 = icmp ult i64 %124, %125
  br i1 %126, label %127, label %129

127:                                              ; preds = %117
  %128 = load i64, ptr %4, align 8
  br label %131

129:                                              ; preds = %117
  %130 = load i64, ptr %5, align 8
  br label %131

131:                                              ; preds = %129, %127
  %132 = phi i64 [ %128, %127 ], [ %130, %129 ]
  store i64 %132, ptr %6, align 8
  %133 = load ptr, ptr %2, align 8
  %134 = getelementptr inbounds nuw %struct.BufferImpl, ptr %133, i32 0, i32 2
  %135 = load ptr, ptr %134, align 8
  %136 = load ptr, ptr %2, align 8
  %137 = getelementptr inbounds nuw %struct.BufferImpl, ptr %136, i32 0, i32 1
  %138 = load i64, ptr %137, align 8
  %139 = getelementptr inbounds nuw i8, ptr %135, i64 %138
  %140 = load ptr, ptr %3, align 8
  %141 = load i64, ptr %6, align 8
  %142 = load ptr, ptr %2, align 8
  %143 = getelementptr inbounds nuw %struct.BufferImpl, ptr %142, i32 0, i32 2
  %144 = load ptr, ptr %143, align 8
  %145 = load ptr, ptr %2, align 8
  %146 = getelementptr inbounds nuw %struct.BufferImpl, ptr %145, i32 0, i32 1
  %147 = load i64, ptr %146, align 8
  %148 = getelementptr inbounds nuw i8, ptr %144, i64 %147
  %149 = call i64 @llvm.objectsize.i64.p0(ptr %148, i1 false, i1 true, i1 false)
  %150 = call ptr @__memcpy_chk(ptr noundef %139, ptr noundef %140, i64 noundef %141, i64 noundef %149) #14
  %151 = load i64, ptr %6, align 8
  %152 = load ptr, ptr %2, align 8
  %153 = getelementptr inbounds nuw %struct.BufferImpl, ptr %152, i32 0, i32 1
  %154 = load i64, ptr %153, align 8
  %155 = add i64 %154, %151
  store i64 %155, ptr %153, align 8
  %156 = load i64, ptr %6, align 8
  %157 = load ptr, ptr %3, align 8
  %158 = getelementptr inbounds nuw i8, ptr %157, i64 %156
  store ptr %158, ptr %3, align 8
  %159 = load i64, ptr %6, align 8
  %160 = load i64, ptr %4, align 8
  %161 = sub i64 %160, %159
  store i64 %161, ptr %4, align 8
  br label %105, !llvm.loop !14

162:                                              ; preds = %103, %105
  br label %186

163:                                              ; preds = %1
  %164 = getelementptr inbounds nuw %struct.Array, ptr %16, i32 0, i32 1
  %165 = load ptr, ptr %164, align 8
  %166 = icmp ne ptr %165, null
  br i1 %166, label %167, label %183

167:                                              ; preds = %163
  %168 = getelementptr inbounds nuw %struct.Array, ptr %16, i32 0, i32 1
  %169 = load ptr, ptr %168, align 8
  %170 = getelementptr inbounds [2 x %struct.iovec], ptr %18, i64 0, i64 0
  %171 = getelementptr inbounds nuw %struct.iovec, ptr %170, i32 0, i32 0
  store ptr %169, ptr %171, align 8
  %172 = getelementptr inbounds nuw %struct.Array, ptr %16, i32 0, i32 0
  %173 = load i32, ptr %172, align 8
  %174 = sext i32 %173 to i64
  %175 = getelementptr inbounds [2 x %struct.iovec], ptr %18, i64 0, i64 0
  %176 = getelementptr inbounds nuw %struct.iovec, ptr %175, i32 0, i32 1
  store i64 %174, ptr %176, align 8
  %177 = getelementptr inbounds [2 x %struct.iovec], ptr %18, i64 0, i64 1
  %178 = getelementptr inbounds nuw %struct.iovec, ptr %177, i32 0, i32 0
  store ptr @.str.1, ptr %178, align 8
  %179 = getelementptr inbounds [2 x %struct.iovec], ptr %18, i64 0, i64 1
  %180 = getelementptr inbounds nuw %struct.iovec, ptr %179, i32 0, i32 1
  store i64 1, ptr %180, align 8
  %181 = getelementptr inbounds [2 x %struct.iovec], ptr %18, i64 0, i64 0
  %182 = call i64 @"\01_writev"(i32 noundef 1, ptr noundef %181, i32 noundef 2)
  br label %185

183:                                              ; preds = %163
  %184 = call i64 @"\01_write"(i32 noundef 1, ptr noundef @.str.1, i64 noundef 1)
  br label %185

185:                                              ; preds = %183, %167
  br label %186

186:                                              ; preds = %185, %162
  ret void
}

declare i64 @"\01_writev"(i32 noundef, ptr noundef, i32 noundef) #4

; Function Attrs: noinline nounwind optnone ssp uwtable(sync)
define internal [2 x i64] @substring([2 x i64] %0, i32 noundef %1, i32 noundef %2) #3 {
  %4 = alloca %struct.Array, align 8
  %5 = alloca %struct.Array, align 8
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  %8 = alloca ptr, align 8
  store [2 x i64] %0, ptr %5, align 8
  store i32 %1, ptr %6, align 4
  store i32 %2, ptr %7, align 4
  %9 = load i32, ptr %6, align 4
  %10 = icmp slt i32 %9, 0
  br i1 %10, label %14, label %11

11:                                               ; preds = %3
  %12 = load i32, ptr %7, align 4
  %13 = icmp slt i32 %12, 0
  br i1 %13, label %14, label %15

14:                                               ; preds = %11, %3
  call void @mml_panic(ptr noundef @.str.3)
  br label %15

15:                                               ; preds = %14, %11
  %16 = load i32, ptr %6, align 4
  %17 = getelementptr inbounds nuw %struct.Array, ptr %5, i32 0, i32 0
  %18 = load i32, ptr %17, align 8
  %19 = icmp sge i32 %16, %18
  br i1 %19, label %24, label %20

20:                                               ; preds = %15
  %21 = getelementptr inbounds nuw %struct.Array, ptr %5, i32 0, i32 1
  %22 = load ptr, ptr %21, align 8
  %23 = icmp ne ptr %22, null
  br i1 %23, label %28, label %24

24:                                               ; preds = %20, %15
  %25 = getelementptr inbounds nuw %struct.Array, ptr %4, i32 0, i32 0
  store i32 0, ptr %25, align 8
  %26 = getelementptr i8, ptr %4, i64 4
  call void @llvm.memset.p0.i64(ptr align 4 %26, i8 0, i64 4, i1 false)
  %27 = getelementptr inbounds nuw %struct.Array, ptr %4, i32 0, i32 1
  store ptr null, ptr %27, align 8
  br label %69

28:                                               ; preds = %20
  %29 = load i32, ptr %7, align 4
  %30 = getelementptr inbounds nuw %struct.Array, ptr %5, i32 0, i32 0
  %31 = load i32, ptr %30, align 8
  %32 = load i32, ptr %6, align 4
  %33 = sub nsw i32 %31, %32
  %34 = icmp sgt i32 %29, %33
  br i1 %34, label %35, label %40

35:                                               ; preds = %28
  %36 = getelementptr inbounds nuw %struct.Array, ptr %5, i32 0, i32 0
  %37 = load i32, ptr %36, align 8
  %38 = load i32, ptr %6, align 4
  %39 = sub nsw i32 %37, %38
  store i32 %39, ptr %7, align 4
  br label %40

40:                                               ; preds = %35, %28
  %41 = load i32, ptr %7, align 4
  %42 = sext i32 %41 to i64
  %43 = add i64 %42, 1
  %44 = call ptr @malloc(i64 noundef %43) #16
  store ptr %44, ptr %8, align 8
  %45 = load ptr, ptr %8, align 8
  %46 = icmp ne ptr %45, null
  br i1 %46, label %48, label %47

47:                                               ; preds = %40
  call void @mml_sys_oom_abort()
  br label %48

48:                                               ; preds = %47, %40
  %49 = load ptr, ptr %8, align 8
  %50 = getelementptr inbounds nuw %struct.Array, ptr %5, i32 0, i32 1
  %51 = load ptr, ptr %50, align 8
  %52 = load i32, ptr %6, align 4
  %53 = sext i32 %52 to i64
  %54 = getelementptr inbounds i8, ptr %51, i64 %53
  %55 = load i32, ptr %7, align 4
  %56 = sext i32 %55 to i64
  %57 = load ptr, ptr %8, align 8
  %58 = call i64 @llvm.objectsize.i64.p0(ptr %57, i1 false, i1 true, i1 false)
  %59 = call ptr @__memcpy_chk(ptr noundef %49, ptr noundef %54, i64 noundef %56, i64 noundef %58) #14
  %60 = load ptr, ptr %8, align 8
  %61 = load i32, ptr %7, align 4
  %62 = sext i32 %61 to i64
  %63 = getelementptr inbounds i8, ptr %60, i64 %62
  store i8 0, ptr %63, align 1
  %64 = getelementptr inbounds nuw %struct.Array, ptr %4, i32 0, i32 0
  %65 = load i32, ptr %7, align 4
  store i32 %65, ptr %64, align 8
  %66 = getelementptr i8, ptr %4, i64 4
  call void @llvm.memset.p0.i64(ptr align 4 %66, i8 0, i64 4, i1 false)
  %67 = getelementptr inbounds nuw %struct.Array, ptr %4, i32 0, i32 1
  %68 = load ptr, ptr %8, align 8
  store ptr %68, ptr %67, align 8
  br label %69

69:                                               ; preds = %48, %24
  %70 = load [2 x i64], ptr %4, align 8
  ret [2 x i64] %70
}

; Function Attrs: noinline nounwind optnone ssp uwtable(sync)
define internal [2 x i64] @concat([2 x i64] %0, [2 x i64] %1) #3 {
  %3 = alloca %struct.Array, align 8
  %4 = alloca %struct.Array, align 8
  %5 = alloca %struct.Array, align 8
  %6 = alloca i32, align 4
  %7 = alloca ptr, align 8
  store [2 x i64] %0, ptr %4, align 8
  store [2 x i64] %1, ptr %5, align 8
  %8 = getelementptr inbounds nuw %struct.Array, ptr %4, i32 0, i32 1
  %9 = load ptr, ptr %8, align 8
  %10 = icmp ne ptr %9, null
  br i1 %10, label %19, label %11

11:                                               ; preds = %2
  %12 = getelementptr inbounds nuw %struct.Array, ptr %5, i32 0, i32 1
  %13 = load ptr, ptr %12, align 8
  %14 = icmp ne ptr %13, null
  br i1 %14, label %19, label %15

15:                                               ; preds = %11
  %16 = getelementptr inbounds nuw %struct.Array, ptr %3, i32 0, i32 0
  store i32 0, ptr %16, align 8
  %17 = getelementptr i8, ptr %3, i64 4
  call void @llvm.memset.p0.i64(ptr align 4 %17, i8 0, i64 4, i1 false)
  %18 = getelementptr inbounds nuw %struct.Array, ptr %3, i32 0, i32 1
  store ptr null, ptr %18, align 8
  br label %89

19:                                               ; preds = %11, %2
  %20 = getelementptr inbounds nuw %struct.Array, ptr %4, i32 0, i32 1
  %21 = load ptr, ptr %20, align 8
  %22 = icmp ne ptr %21, null
  br i1 %22, label %28, label %23

23:                                               ; preds = %19
  %24 = getelementptr inbounds nuw %struct.Array, ptr %5, i32 0, i32 0
  %25 = load i32, ptr %24, align 8
  %26 = load [2 x i64], ptr %5, align 8
  %27 = call [2 x i64] @substring([2 x i64] %26, i32 noundef 0, i32 noundef %25)
  store [2 x i64] %27, ptr %3, align 8
  br label %89

28:                                               ; preds = %19
  %29 = getelementptr inbounds nuw %struct.Array, ptr %5, i32 0, i32 1
  %30 = load ptr, ptr %29, align 8
  %31 = icmp ne ptr %30, null
  br i1 %31, label %37, label %32

32:                                               ; preds = %28
  %33 = getelementptr inbounds nuw %struct.Array, ptr %4, i32 0, i32 0
  %34 = load i32, ptr %33, align 8
  %35 = load [2 x i64], ptr %4, align 8
  %36 = call [2 x i64] @substring([2 x i64] %35, i32 noundef 0, i32 noundef %34)
  store [2 x i64] %36, ptr %3, align 8
  br label %89

37:                                               ; preds = %28
  %38 = getelementptr inbounds nuw %struct.Array, ptr %4, i32 0, i32 0
  %39 = load i32, ptr %38, align 8
  %40 = sext i32 %39 to i64
  %41 = getelementptr inbounds nuw %struct.Array, ptr %5, i32 0, i32 0
  %42 = load i32, ptr %41, align 8
  %43 = sext i32 %42 to i64
  %44 = add i64 %40, %43
  %45 = call i32 @checked_length(i64 noundef %44)
  store i32 %45, ptr %6, align 4
  %46 = load i32, ptr %6, align 4
  %47 = sext i32 %46 to i64
  %48 = add i64 %47, 1
  %49 = call ptr @malloc(i64 noundef %48) #16
  store ptr %49, ptr %7, align 8
  %50 = load ptr, ptr %7, align 8
  %51 = icmp ne ptr %50, null
  br i1 %51, label %53, label %52

52:                                               ; preds = %37
  call void @mml_sys_oom_abort()
  br label %53

53:                                               ; preds = %52, %37
  %54 = load ptr, ptr %7, align 8
  %55 = getelementptr inbounds nuw %struct.Array, ptr %4, i32 0, i32 1
  %56 = load ptr, ptr %55, align 8
  %57 = getelementptr inbounds nuw %struct.Array, ptr %4, i32 0, i32 0
  %58 = load i32, ptr %57, align 8
  %59 = sext i32 %58 to i64
  %60 = load ptr, ptr %7, align 8
  %61 = call i64 @llvm.objectsize.i64.p0(ptr %60, i1 false, i1 true, i1 false)
  %62 = call ptr @__memcpy_chk(ptr noundef %54, ptr noundef %56, i64 noundef %59, i64 noundef %61) #14
  %63 = load ptr, ptr %7, align 8
  %64 = getelementptr inbounds nuw %struct.Array, ptr %4, i32 0, i32 0
  %65 = load i32, ptr %64, align 8
  %66 = sext i32 %65 to i64
  %67 = getelementptr inbounds i8, ptr %63, i64 %66
  %68 = getelementptr inbounds nuw %struct.Array, ptr %5, i32 0, i32 1
  %69 = load ptr, ptr %68, align 8
  %70 = getelementptr inbounds nuw %struct.Array, ptr %5, i32 0, i32 0
  %71 = load i32, ptr %70, align 8
  %72 = sext i32 %71 to i64
  %73 = load ptr, ptr %7, align 8
  %74 = getelementptr inbounds nuw %struct.Array, ptr %4, i32 0, i32 0
  %75 = load i32, ptr %74, align 8
  %76 = sext i32 %75 to i64
  %77 = getelementptr inbounds i8, ptr %73, i64 %76
  %78 = call i64 @llvm.objectsize.i64.p0(ptr %77, i1 false, i1 true, i1 false)
  %79 = call ptr @__memcpy_chk(ptr noundef %67, ptr noundef %69, i64 noundef %72, i64 noundef %78) #14
  %80 = load ptr, ptr %7, align 8
  %81 = load i32, ptr %6, align 4
  %82 = sext i32 %81 to i64
  %83 = getelementptr inbounds i8, ptr %80, i64 %82
  store i8 0, ptr %83, align 1
  %84 = getelementptr inbounds nuw %struct.Array, ptr %3, i32 0, i32 0
  %85 = load i32, ptr %6, align 4
  store i32 %85, ptr %84, align 8
  %86 = getelementptr i8, ptr %3, i64 4
  call void @llvm.memset.p0.i64(ptr align 4 %86, i8 0, i64 4, i1 false)
  %87 = getelementptr inbounds nuw %struct.Array, ptr %3, i32 0, i32 1
  %88 = load ptr, ptr %7, align 8
  store ptr %88, ptr %87, align 8
  br label %89

89:                                               ; preds = %53, %32, %23, %15
  %90 = load [2 x i64], ptr %3, align 8
  ret [2 x i64] %90
}

; Function Attrs: noinline nounwind optnone ssp uwtable(sync)
define internal [2 x i64] @int_to_str(i32 noundef %0) #3 {
  %2 = alloca i64, align 8
  %3 = alloca ptr, align 8
  %4 = alloca i64, align 8
  %5 = alloca i32, align 4
  %6 = alloca [10 x i8], align 1
  %7 = alloca i64, align 8
  %8 = alloca i64, align 8
  %9 = alloca i32, align 4
  %10 = alloca i32, align 4
  %11 = alloca i32, align 4
  %12 = alloca %struct.Array, align 8
  %13 = alloca i32, align 4
  %14 = alloca [12 x i8], align 1
  %15 = alloca i64, align 8
  %16 = alloca ptr, align 8
  store i32 %0, ptr %13, align 4
  %17 = getelementptr inbounds [12 x i8], ptr %14, i64 0, i64 0
  %18 = load i32, ptr %13, align 4
  store ptr %17, ptr %3, align 8
  store i64 12, ptr %4, align 8
  store i32 %18, ptr %5, align 4
  %19 = load ptr, ptr %3, align 8
  %20 = icmp ne ptr %19, null
  br i1 %20, label %21, label %24

21:                                               ; preds = %1
  %22 = load i64, ptr %4, align 8
  %23 = icmp eq i64 %22, 0
  br i1 %23, label %24, label %25

24:                                               ; preds = %21, %1
  store i64 0, ptr %2, align 8
  br label %81

25:                                               ; preds = %21
  store i64 0, ptr %7, align 8
  store i64 0, ptr %8, align 8
  %26 = load i32, ptr %5, align 4
  store i32 %26, ptr %9, align 4
  %27 = load i32, ptr %5, align 4
  %28 = icmp slt i32 %27, 0
  br i1 %28, label %29, label %42

29:                                               ; preds = %25
  %30 = load i64, ptr %8, align 8
  %31 = add i64 %30, 1
  %32 = load i64, ptr %4, align 8
  %33 = icmp uge i64 %31, %32
  br i1 %33, label %34, label %35

34:                                               ; preds = %29
  store i64 0, ptr %2, align 8
  br label %81

35:                                               ; preds = %29
  %36 = load ptr, ptr %3, align 8
  %37 = load i64, ptr %8, align 8
  %38 = add i64 %37, 1
  store i64 %38, ptr %8, align 8
  %39 = getelementptr inbounds nuw i8, ptr %36, i64 %37
  store i8 45, ptr %39, align 1
  %40 = load i32, ptr %5, align 4
  %41 = sub i32 0, %40
  store i32 %41, ptr %9, align 4
  br label %42

42:                                               ; preds = %35, %25
  br label %43

43:                                               ; preds = %43, %42
  %44 = load i32, ptr %9, align 4
  %45 = udiv i32 %44, 10
  store i32 %45, ptr %10, align 4
  %46 = load i32, ptr %9, align 4
  %47 = load i32, ptr %10, align 4
  %48 = mul i32 %47, 10
  %49 = sub i32 %46, %48
  store i32 %49, ptr %11, align 4
  %50 = load i32, ptr %11, align 4
  %51 = add i32 48, %50
  %52 = trunc i32 %51 to i8
  %53 = load i64, ptr %7, align 8
  %54 = add i64 %53, 1
  store i64 %54, ptr %7, align 8
  %55 = getelementptr inbounds nuw [10 x i8], ptr %6, i64 0, i64 %53
  store i8 %52, ptr %55, align 1
  %56 = load i32, ptr %10, align 4
  store i32 %56, ptr %9, align 4
  %57 = load i32, ptr %9, align 4
  %58 = icmp ugt i32 %57, 0
  br i1 %58, label %43, label %59, !llvm.loop !16

59:                                               ; preds = %43
  %60 = load i64, ptr %8, align 8
  %61 = load i64, ptr %7, align 8
  %62 = add i64 %60, %61
  %63 = load i64, ptr %4, align 8
  %64 = icmp uge i64 %62, %63
  br i1 %64, label %65, label %66

65:                                               ; preds = %59
  store i64 0, ptr %2, align 8
  br label %81

66:                                               ; preds = %59
  br label %67

67:                                               ; preds = %70, %66
  %68 = load i64, ptr %7, align 8
  %69 = icmp ugt i64 %68, 0
  br i1 %69, label %70, label %79

70:                                               ; preds = %67
  %71 = load i64, ptr %7, align 8
  %72 = add i64 %71, -1
  store i64 %72, ptr %7, align 8
  %73 = getelementptr inbounds nuw [10 x i8], ptr %6, i64 0, i64 %72
  %74 = load i8, ptr %73, align 1
  %75 = load ptr, ptr %3, align 8
  %76 = load i64, ptr %8, align 8
  %77 = add i64 %76, 1
  store i64 %77, ptr %8, align 8
  %78 = getelementptr inbounds nuw i8, ptr %75, i64 %76
  store i8 %74, ptr %78, align 1
  br label %67, !llvm.loop !17

79:                                               ; preds = %67
  %80 = load i64, ptr %8, align 8
  store i64 %80, ptr %2, align 8
  br label %81

81:                                               ; preds = %24, %34, %65, %79
  %82 = load i64, ptr %2, align 8
  store i64 %82, ptr %15, align 8
  %83 = load i64, ptr %15, align 8
  %84 = add i64 %83, 1
  %85 = call ptr @malloc(i64 noundef %84) #16
  store ptr %85, ptr %16, align 8
  %86 = load ptr, ptr %16, align 8
  %87 = icmp ne ptr %86, null
  br i1 %87, label %89, label %88

88:                                               ; preds = %81
  call void @mml_sys_oom_abort()
  br label %89

89:                                               ; preds = %88, %81
  %90 = load ptr, ptr %16, align 8
  %91 = getelementptr inbounds [12 x i8], ptr %14, i64 0, i64 0
  %92 = load i64, ptr %15, align 8
  %93 = load ptr, ptr %16, align 8
  %94 = call i64 @llvm.objectsize.i64.p0(ptr %93, i1 false, i1 true, i1 false)
  %95 = call ptr @__memcpy_chk(ptr noundef %90, ptr noundef %91, i64 noundef %92, i64 noundef %94) #14
  %96 = load ptr, ptr %16, align 8
  %97 = load i64, ptr %15, align 8
  %98 = getelementptr inbounds nuw i8, ptr %96, i64 %97
  store i8 0, ptr %98, align 1
  %99 = getelementptr inbounds nuw %struct.Array, ptr %12, i32 0, i32 0
  %100 = load i64, ptr %15, align 8
  %101 = trunc i64 %100 to i32
  store i32 %101, ptr %99, align 8
  %102 = getelementptr i8, ptr %12, i64 4
  call void @llvm.memset.p0.i64(ptr align 4 %102, i8 0, i64 4, i1 false)
  %103 = getelementptr inbounds nuw %struct.Array, ptr %12, i32 0, i32 1
  %104 = load ptr, ptr %16, align 8
  store ptr %104, ptr %103, align 8
  %105 = load [2 x i64], ptr %12, align 8
  ret [2 x i64] %105
}

; Function Attrs: noinline nounwind optnone ssp uwtable(sync)
define internal i32 @str_to_int([2 x i64] %0) #3 {
  %2 = alloca %struct.Array, align 8
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca i64, align 8
  %6 = alloca i64, align 8
  %7 = alloca i8, align 1
  %8 = alloca i32, align 4
  store [2 x i64] %0, ptr %2, align 8
  %9 = getelementptr inbounds nuw %struct.Array, ptr %2, i32 0, i32 1
  %10 = load ptr, ptr %9, align 8
  %11 = icmp ne ptr %10, null
  br i1 %11, label %12, label %16

12:                                               ; preds = %1
  %13 = getelementptr inbounds nuw %struct.Array, ptr %2, i32 0, i32 0
  %14 = load i32, ptr %13, align 8
  %15 = icmp eq i32 %14, 0
  br i1 %15, label %16, label %17

16:                                               ; preds = %12, %1
  call void @mml_panic(ptr noundef @.str.18)
  br label %17

17:                                               ; preds = %16, %12
  store i32 0, ptr %3, align 4
  store i32 1, ptr %4, align 4
  %18 = getelementptr inbounds nuw %struct.Array, ptr %2, i32 0, i32 1
  %19 = load ptr, ptr %18, align 8
  %20 = getelementptr inbounds i8, ptr %19, i64 0
  %21 = load i8, ptr %20, align 1
  %22 = sext i8 %21 to i32
  %23 = icmp eq i32 %22, 45
  br i1 %23, label %31, label %24

24:                                               ; preds = %17
  %25 = getelementptr inbounds nuw %struct.Array, ptr %2, i32 0, i32 1
  %26 = load ptr, ptr %25, align 8
  %27 = getelementptr inbounds i8, ptr %26, i64 0
  %28 = load i8, ptr %27, align 1
  %29 = sext i8 %28 to i32
  %30 = icmp eq i32 %29, 43
  br i1 %30, label %31, label %40

31:                                               ; preds = %24, %17
  %32 = getelementptr inbounds nuw %struct.Array, ptr %2, i32 0, i32 1
  %33 = load ptr, ptr %32, align 8
  %34 = getelementptr inbounds i8, ptr %33, i64 0
  %35 = load i8, ptr %34, align 1
  %36 = sext i8 %35 to i32
  %37 = icmp eq i32 %36, 45
  %38 = zext i1 %37 to i64
  %39 = select i1 %37, i32 -1, i32 1
  store i32 %39, ptr %4, align 4
  store i32 1, ptr %3, align 4
  br label %40

40:                                               ; preds = %31, %24
  %41 = load i32, ptr %3, align 4
  %42 = getelementptr inbounds nuw %struct.Array, ptr %2, i32 0, i32 0
  %43 = load i32, ptr %42, align 8
  %44 = icmp sge i32 %41, %43
  br i1 %44, label %45, label %46

45:                                               ; preds = %40
  call void @mml_panic(ptr noundef @.str.19)
  br label %46

46:                                               ; preds = %45, %40
  store i64 0, ptr %5, align 8
  %47 = load i32, ptr %4, align 4
  %48 = icmp slt i32 %47, 0
  %49 = zext i1 %48 to i64
  %50 = select i1 %48, i64 2147483648, i64 2147483647
  store i64 %50, ptr %6, align 8
  br label %51

51:                                               ; preds = %89, %46
  %52 = load i32, ptr %3, align 4
  %53 = getelementptr inbounds nuw %struct.Array, ptr %2, i32 0, i32 0
  %54 = load i32, ptr %53, align 8
  %55 = icmp slt i32 %52, %54
  br i1 %55, label %56, label %92

56:                                               ; preds = %51
  %57 = getelementptr inbounds nuw %struct.Array, ptr %2, i32 0, i32 1
  %58 = load ptr, ptr %57, align 8
  %59 = load i32, ptr %3, align 4
  %60 = sext i32 %59 to i64
  %61 = getelementptr inbounds i8, ptr %58, i64 %60
  %62 = load i8, ptr %61, align 1
  store i8 %62, ptr %7, align 1
  %63 = load i8, ptr %7, align 1
  %64 = sext i8 %63 to i32
  %65 = icmp slt i32 %64, 48
  br i1 %65, label %70, label %66

66:                                               ; preds = %56
  %67 = load i8, ptr %7, align 1
  %68 = sext i8 %67 to i32
  %69 = icmp sgt i32 %68, 57
  br i1 %69, label %70, label %71

70:                                               ; preds = %66, %56
  call void @mml_panic(ptr noundef @.str.20)
  br label %71

71:                                               ; preds = %70, %66
  %72 = load i8, ptr %7, align 1
  %73 = sext i8 %72 to i32
  %74 = sub nsw i32 %73, 48
  store i32 %74, ptr %8, align 4
  %75 = load i64, ptr %5, align 8
  %76 = load i64, ptr %6, align 8
  %77 = load i32, ptr %8, align 4
  %78 = sext i32 %77 to i64
  %79 = sub nsw i64 %76, %78
  %80 = sdiv i64 %79, 10
  %81 = icmp sgt i64 %75, %80
  br i1 %81, label %82, label %83

82:                                               ; preds = %71
  call void @mml_panic(ptr noundef @.str.21)
  br label %83

83:                                               ; preds = %82, %71
  %84 = load i64, ptr %5, align 8
  %85 = mul nsw i64 %84, 10
  %86 = load i32, ptr %8, align 4
  %87 = sext i32 %86 to i64
  %88 = add nsw i64 %85, %87
  store i64 %88, ptr %5, align 8
  br label %89

89:                                               ; preds = %83
  %90 = load i32, ptr %3, align 4
  %91 = add nsw i32 %90, 1
  store i32 %91, ptr %3, align 4
  br label %51, !llvm.loop !18

92:                                               ; preds = %51
  %93 = load i64, ptr %5, align 8
  %94 = load i32, ptr %4, align 4
  %95 = sext i32 %94 to i64
  %96 = mul nsw i64 %93, %95
  %97 = trunc i64 %96 to i32
  ret i32 %97
}

; Function Attrs: noreturn
declare void @exit(i32 noundef) #9

; Function Attrs: noinline nounwind optnone ssp uwtable(sync)
define internal ptr @__mml_array_allocate(i32 noundef %0, i64 noundef %1, i64 noundef %2) #3 {
  %4 = alloca ptr, align 8
  %5 = alloca i32, align 4
  %6 = alloca i64, align 8
  %7 = alloca i64, align 8
  %8 = alloca i64, align 8
  %9 = alloca ptr, align 8
  store i32 %0, ptr %5, align 4
  store i64 %1, ptr %6, align 8
  store i64 %2, ptr %7, align 8
  %10 = load i32, ptr %5, align 4
  %11 = icmp slt i32 %10, 0
  br i1 %11, label %12, label %13

12:                                               ; preds = %3
  call void @mml_panic(ptr noundef @.str.26)
  br label %13

13:                                               ; preds = %12, %3
  %14 = load i32, ptr %5, align 4
  %15 = icmp eq i32 %14, 0
  br i1 %15, label %19, label %16

16:                                               ; preds = %13
  %17 = load i64, ptr %6, align 8
  %18 = icmp eq i64 %17, 0
  br i1 %18, label %19, label %20

19:                                               ; preds = %16, %13
  store ptr null, ptr %4, align 8
  br label %48

20:                                               ; preds = %16
  %21 = load i64, ptr %6, align 8
  %22 = load i32, ptr %5, align 4
  %23 = sext i32 %22 to i64
  %24 = udiv i64 -1, %23
  %25 = icmp ugt i64 %21, %24
  br i1 %25, label %26, label %27

26:                                               ; preds = %20
  call void @mml_panic(ptr noundef @.str.27)
  br label %27

27:                                               ; preds = %26, %20
  %28 = load i32, ptr %5, align 4
  %29 = sext i32 %28 to i64
  %30 = load i64, ptr %6, align 8
  %31 = mul i64 %29, %30
  store i64 %31, ptr %8, align 8
  %32 = load i64, ptr %7, align 8
  %33 = icmp ugt i64 %32, 8
  br i1 %33, label %34, label %38

34:                                               ; preds = %27
  %35 = load i64, ptr %7, align 8
  %36 = load i64, ptr %8, align 8
  %37 = call ptr @aligned_alloc(i64 noundef %35, i64 noundef %36) #17
  call void @llvm.assume(i1 true) [ "align"(ptr %37, i64 %35) ]
  br label %41

38:                                               ; preds = %27
  %39 = load i64, ptr %8, align 8
  %40 = call ptr @malloc(i64 noundef %39) #16
  br label %41

41:                                               ; preds = %38, %34
  %42 = phi ptr [ %37, %34 ], [ %40, %38 ]
  store ptr %42, ptr %9, align 8
  %43 = load ptr, ptr %9, align 8
  %44 = icmp ne ptr %43, null
  br i1 %44, label %46, label %45

45:                                               ; preds = %41
  call void @mml_sys_oom_abort()
  br label %46

46:                                               ; preds = %45, %41
  %47 = load ptr, ptr %9, align 8
  store ptr %47, ptr %4, align 8
  br label %48

48:                                               ; preds = %46, %19
  %49 = load ptr, ptr %4, align 8
  ret ptr %49
}

; Function Attrs: allocsize(1)
declare ptr @aligned_alloc(i64 noundef, i64 noundef) #10

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: write)
declare void @llvm.assume(i1 noundef) #11

; Function Attrs: noinline nounwind optnone ssp uwtable(sync)
define internal void @__mml_array_check(i32 noundef %0, i32 noundef %1) #3 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 %0, ptr %3, align 4
  store i32 %1, ptr %4, align 4
  %5 = load i32, ptr %4, align 4
  %6 = load i32, ptr %3, align 4
  %7 = icmp uge i32 %5, %6
  br i1 %7, label %8, label %11

8:                                                ; preds = %2
  %9 = load i32, ptr %3, align 4
  %10 = load i32, ptr %4, align 4
  call void @array_index_fail(i32 noundef %9, i32 noundef %10) #18
  unreachable

11:                                               ; preds = %2
  ret void
}

; Function Attrs: cold noinline noreturn nounwind optnone ssp uwtable(sync)
define internal void @array_index_fail(i32 noundef %0, i32 noundef %1) #12 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 %0, ptr %3, align 4
  store i32 %1, ptr %4, align 4
  %5 = load ptr, ptr @__stderrp, align 8
  %6 = load i32, ptr %4, align 4
  %7 = load i32, ptr %3, align 4
  %8 = call i32 (ptr, ptr, ...) @fprintf(ptr noundef %5, ptr noundef @.str.33, i32 noundef %6, i32 noundef %7) #14
  %9 = load ptr, ptr @__stderrp, align 8
  %10 = call i32 @fflush(ptr noundef %9)
  call void @exit(i32 noundef 1) #19
  unreachable
}

; Function Attrs: nounwind
declare i32 @fprintf(ptr noundef, ptr noundef, ...) #5

declare i32 @fflush(ptr noundef) #4

; Function Attrs: noinline nounwind optnone ssp uwtable(sync)
define internal void @__free_String([2 x i64] %0) #3 {
  %2 = alloca %struct.Array, align 8
  store [2 x i64] %0, ptr %2, align 8
  %3 = getelementptr inbounds nuw %struct.Array, ptr %2, i32 0, i32 1
  %4 = load ptr, ptr %3, align 8
  %5 = icmp ne ptr %4, null
  br i1 %5, label %6, label %9

6:                                                ; preds = %1
  %7 = getelementptr inbounds nuw %struct.Array, ptr %2, i32 0, i32 1
  %8 = load ptr, ptr %7, align 8
  call void @free(ptr noundef %8)
  br label %9

9:                                                ; preds = %6, %1
  ret void
}

; Function Attrs: noinline nounwind optnone ssp uwtable(sync)
define internal void @mml_free_raw(ptr noundef %0) #3 {
  %2 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8
  %3 = load ptr, ptr %2, align 8
  %4 = icmp ne ptr %3, null
  br i1 %4, label %5, label %7

5:                                                ; preds = %1
  %6 = load ptr, ptr %2, align 8
  call void @free(ptr noundef %6)
  br label %7

7:                                                ; preds = %5, %1
  ret void
}

; Function Attrs: noinline nounwind optnone ssp uwtable(sync)
define internal [2 x i64] @__clone_String([2 x i64] %0) #3 {
  %2 = alloca %struct.Array, align 8
  %3 = alloca %struct.Array, align 8
  %4 = alloca ptr, align 8
  store [2 x i64] %0, ptr %3, align 8
  %5 = getelementptr inbounds nuw %struct.Array, ptr %3, i32 0, i32 1
  %6 = load ptr, ptr %5, align 8
  %7 = icmp ne ptr %6, null
  br i1 %7, label %8, label %12

8:                                                ; preds = %1
  %9 = getelementptr inbounds nuw %struct.Array, ptr %3, i32 0, i32 0
  %10 = load i32, ptr %9, align 8
  %11 = icmp eq i32 %10, 0
  br i1 %11, label %12, label %16

12:                                               ; preds = %8, %1
  %13 = getelementptr inbounds nuw %struct.Array, ptr %2, i32 0, i32 0
  store i32 0, ptr %13, align 8
  %14 = getelementptr i8, ptr %2, i64 4
  call void @llvm.memset.p0.i64(ptr align 4 %14, i8 0, i64 4, i1 false)
  %15 = getelementptr inbounds nuw %struct.Array, ptr %2, i32 0, i32 1
  store ptr null, ptr %15, align 8
  br label %46

16:                                               ; preds = %8
  %17 = getelementptr inbounds nuw %struct.Array, ptr %3, i32 0, i32 0
  %18 = load i32, ptr %17, align 8
  %19 = sext i32 %18 to i64
  %20 = add i64 %19, 1
  %21 = call ptr @malloc(i64 noundef %20) #16
  store ptr %21, ptr %4, align 8
  %22 = load ptr, ptr %4, align 8
  %23 = icmp ne ptr %22, null
  br i1 %23, label %25, label %24

24:                                               ; preds = %16
  call void @mml_sys_oom_abort()
  br label %25

25:                                               ; preds = %24, %16
  %26 = load ptr, ptr %4, align 8
  %27 = getelementptr inbounds nuw %struct.Array, ptr %3, i32 0, i32 1
  %28 = load ptr, ptr %27, align 8
  %29 = getelementptr inbounds nuw %struct.Array, ptr %3, i32 0, i32 0
  %30 = load i32, ptr %29, align 8
  %31 = sext i32 %30 to i64
  %32 = load ptr, ptr %4, align 8
  %33 = call i64 @llvm.objectsize.i64.p0(ptr %32, i1 false, i1 true, i1 false)
  %34 = call ptr @__memcpy_chk(ptr noundef %26, ptr noundef %28, i64 noundef %31, i64 noundef %33) #14
  %35 = load ptr, ptr %4, align 8
  %36 = getelementptr inbounds nuw %struct.Array, ptr %3, i32 0, i32 0
  %37 = load i32, ptr %36, align 8
  %38 = sext i32 %37 to i64
  %39 = getelementptr inbounds i8, ptr %35, i64 %38
  store i8 0, ptr %39, align 1
  %40 = getelementptr inbounds nuw %struct.Array, ptr %2, i32 0, i32 0
  %41 = getelementptr inbounds nuw %struct.Array, ptr %3, i32 0, i32 0
  %42 = load i32, ptr %41, align 8
  store i32 %42, ptr %40, align 8
  %43 = getelementptr i8, ptr %2, i64 4
  call void @llvm.memset.p0.i64(ptr align 4 %43, i8 0, i64 4, i1 false)
  %44 = getelementptr inbounds nuw %struct.Array, ptr %2, i32 0, i32 1
  %45 = load ptr, ptr %4, align 8
  store ptr %45, ptr %44, align 8
  br label %46

46:                                               ; preds = %25, %12
  %47 = load [2 x i64], ptr %2, align 8
  ret [2 x i64] %47
}

; Function Attrs: noinline nounwind optnone ssp uwtable(sync)
define internal [2 x i64] @mml_args_to_array(i32 noundef %0, ptr noundef %1) #3 {
  %3 = alloca %struct.Array, align 8
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca i32, align 4
  %7 = alloca ptr, align 8
  %8 = alloca i32, align 4
  %9 = alloca ptr, align 8
  %10 = alloca %struct.Array, align 8
  %11 = alloca %struct.Array, align 8
  store i32 %0, ptr %4, align 4
  store ptr %1, ptr %5, align 8
  %12 = load i32, ptr %4, align 4
  %13 = icmp sgt i32 %12, 1
  br i1 %13, label %14, label %17

14:                                               ; preds = %2
  %15 = load i32, ptr %4, align 4
  %16 = sub nsw i32 %15, 1
  br label %18

17:                                               ; preds = %2
  br label %18

18:                                               ; preds = %17, %14
  %19 = phi i32 [ %16, %14 ], [ 0, %17 ]
  store i32 %19, ptr %6, align 4
  %20 = load i32, ptr %6, align 4
  %21 = call ptr @__mml_array_allocate(i32 noundef %20, i64 noundef 16, i64 noundef 8)
  store ptr %21, ptr %7, align 8
  store i32 0, ptr %8, align 4
  br label %22

22:                                               ; preds = %46, %18
  %23 = load i32, ptr %8, align 4
  %24 = load i32, ptr %6, align 4
  %25 = icmp slt i32 %23, %24
  br i1 %25, label %26, label %49

26:                                               ; preds = %22
  %27 = load ptr, ptr %5, align 8
  %28 = load i32, ptr %8, align 4
  %29 = add nsw i32 %28, 1
  %30 = sext i32 %29 to i64
  %31 = getelementptr inbounds ptr, ptr %27, i64 %30
  %32 = load ptr, ptr %31, align 8
  store ptr %32, ptr %9, align 8
  %33 = getelementptr inbounds nuw %struct.Array, ptr %10, i32 0, i32 0
  %34 = load ptr, ptr %9, align 8
  %35 = call i64 @strlen(ptr noundef %34) #14
  %36 = call i32 @checked_length(i64 noundef %35)
  store i32 %36, ptr %33, align 8
  %37 = getelementptr i8, ptr %10, i64 4
  call void @llvm.memset.p0.i64(ptr align 4 %37, i8 0, i64 4, i1 false)
  %38 = getelementptr inbounds nuw %struct.Array, ptr %10, i32 0, i32 1
  %39 = load ptr, ptr %9, align 8
  store ptr %39, ptr %38, align 8
  %40 = load ptr, ptr %7, align 8
  %41 = load i32, ptr %8, align 4
  %42 = sext i32 %41 to i64
  %43 = getelementptr inbounds %struct.Array, ptr %40, i64 %42
  %44 = load [2 x i64], ptr %10, align 8
  %45 = call [2 x i64] @__clone_String([2 x i64] %44)
  store [2 x i64] %45, ptr %11, align 8
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %43, ptr align 8 %11, i64 16, i1 false)
  br label %46

46:                                               ; preds = %26
  %47 = load i32, ptr %8, align 4
  %48 = add nsw i32 %47, 1
  store i32 %48, ptr %8, align 4
  br label %22, !llvm.loop !19

49:                                               ; preds = %22
  %50 = getelementptr inbounds nuw %struct.Array, ptr %3, i32 0, i32 0
  %51 = load i32, ptr %6, align 4
  store i32 %51, ptr %50, align 8
  %52 = getelementptr i8, ptr %3, i64 4
  call void @llvm.memset.p0.i64(ptr align 4 %52, i8 0, i64 4, i1 false)
  %53 = getelementptr inbounds nuw %struct.Array, ptr %3, i32 0, i32 1
  %54 = load ptr, ptr %7, align 8
  store ptr %54, ptr %53, align 8
  %55 = load [2 x i64], ptr %3, align 8
  ret [2 x i64] %55
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #13

attributes #0 = { "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #1 = { inlinehint "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #2 = { allocsize(0) "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #3 = { noinline nounwind optnone ssp uwtable(sync) "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #4 = { "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #5 = { nounwind "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #6 = { cold noreturn nounwind "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #7 = { nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #8 = { nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #9 = { noreturn "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #10 = { allocsize(1) "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #11 = { nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: write) }
attributes #12 = { cold noinline noreturn nounwind optnone ssp uwtable(sync) "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #13 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #14 = { nounwind }
attributes #15 = { cold noreturn nounwind }
attributes #16 = { allocsize(0) }
attributes #17 = { allocsize(1) }
attributes #18 = { cold noreturn }
attributes #19 = { noreturn }

!llvm.ident = !{!0}
!llvm.module.flags = !{!1, !2, !3, !4}

!0 = !{!"Homebrew clang version 23.1.1"}
!1 = !{i32 2, !"SDK Version", [2 x i32] [i32 26, i32 5]}
!2 = !{i32 8, !"PIC Level", i32 2}
!3 = !{i32 7, !"uwtable", i32 1}
!4 = !{i32 7, !"frame-pointer", i32 4}
!5 = !{!6, !7, i64 0}
!6 = !{!"__closure_env_0", !7, i64 0}
!7 = !{!"Int", !8, i64 0}
!8 = !{!"MML TBAA Root"}
!9 = !{!10, !7, i64 0}
!10 = !{!"__closure_env_1", !7, i64 0}
!11 = !{!12, !13, i64 0}
!12 = !{!"__closure_env_2", !13, i64 0}
!13 = !{!"Function", !8, i64 0}
!14 = distinct !{!14, !15}
!15 = !{!"llvm.loop.mustprogress"}
!16 = distinct !{!16, !15}
!17 = distinct !{!17, !15}
!18 = distinct !{!18, !15}
!19 = distinct !{!19, !15}
