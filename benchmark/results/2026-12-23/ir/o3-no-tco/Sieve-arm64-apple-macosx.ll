; ModuleID = 'Sieve'
target triple = "arm64-apple-macosx"
target datalayout = "e-m:o-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-n32:64-S128-Fn32"

; Native type definitions
%struct.String = type { i32, i8* }
%struct.IntArray = type { i32, i32* }
%struct.StringArray = type { i32, %struct.String* }
%struct.FloatArray = type { i32, float* }

; String constants
@str.0 = private constant [43 x i8] c"Usage: sieve [limit between 2 and 10000000]", align 1
@str.1 = private constant [14 x i8] c"Primes found: ", align 1

; External functions
declare void @ar_str_set([2 x i64], i32, [2 x i64]) #0
declare [2 x i64] @ar_str_new(i32) #0
declare [2 x i64] @int64_to_str(i64) #0
declare i32 @open_file_read([2 x i64]) #0
declare [2 x i64] @readline() #0
declare noalias i8* @rng_new(i32) #0
declare [2 x i64] @ar_float_new(i32) #0
declare void @mml_free_raw(ptr) #0
declare [2 x i64] @ar_str_get([2 x i64], i32) #0
declare [2 x i64] @mml_args_to_array(i32, ptr) #0
declare void @buffer_write_int(i8*, i32) #0
declare [2 x i64] @ar_int_new(i32) #0
declare i32 @ar_str_len([2 x i64]) #0
declare [2 x i64] @int16_to_str(i16 signext) #0
declare i32 @rng_between(i8*, i32, i32) #0
declare void @__free_FloatArray([2 x i64]) #0
declare i32 @unsafe_ar_int_get([2 x i64], i32) #0
declare [2 x i64] @__clone_String([2 x i64]) #0
declare i32 @open_file_write([2 x i64]) #0
declare void @__free_String([2 x i64]) #0
declare [2 x i64] @cstring_to_str(i8*) #0
declare void @buffer_writeln(i8*, [2 x i64]) #0
declare noalias i8* @__clone_Buffer(i8*) #0
declare void @print([2 x i64]) #0
declare void @ar_int_set([2 x i64], i32, i32) #0
declare [2 x i64] @sizet_to_str(i64) #0
declare void @__free_IntArray([2 x i64]) #0
declare void @close_file(i32) #0
declare [2 x i64] @str_strip_margin([2 x i64]) #0
declare [2 x i64] @concat([2 x i64], [2 x i64]) #0
declare float @unsafe_ar_float_get([2 x i64], i32) #0
declare i32 @ar_float_len([2 x i64]) #0
declare noalias i8* @mkBufferWithSize(i32) #0
declare noalias i8* @to_cstr([2 x i64]) #0
declare [2 x i64] @float_to_str(float) #0
declare i32 @ar_int_get([2 x i64], i32) #0
declare noalias i8* @mkBufferWithFdAndSize(i32, i32) #0
declare void @println([2 x i64]) #0
declare [2 x i64] @char_to_str(i8 signext) #0
declare i32 @ar_int_len([2 x i64]) #0
declare i32 @rng_next(i8*) #0
declare [2 x i64] @unit_to_str() #0
declare noalias i8* @mkBuffer() #0
declare [2 x i64] @__clone_StringArray([2 x i64]) #0
declare void @__free_StringArray([2 x i64]) #0
declare void @buffer_write_byte(i8*, i32) #0
declare void @buffer_write_float(i8*, float) #0
declare void @__free_Buffer(i8*) #0
declare float @ar_float_get([2 x i64], i32) #0
declare zeroext i1 @str_eq([2 x i64], [2 x i64]) #0
declare [2 x i64] @__clone_FloatArray([2 x i64]) #0
declare void @mml_sys_flush() #0
declare void @buffer_writeln_float(i8*, float) #0
declare i32 @open_file_append([2 x i64]) #0
declare [2 x i64] @double_to_str(double) #0
declare void @ar_int_fill([2 x i64], i32) #0
declare void @flush(i8*) #0
declare [2 x i64] @bool_to_str(i1 zeroext) #0
declare noalias i8* @rng_new_random() #0
declare void @unsafe_ar_int_set([2 x i64], i32, i32) #0
declare noalias i8* @mkBufferWithFd(i32) #0
declare noalias i8* @__clone_Rng(i8*) #0
declare [2 x i64] @read_line_fd(i32) #0
declare void @buffer_writeln_int(i8*, i32) #0
declare [2 x i64] @int_to_str(i32) #0
declare i32 @str_to_int([2 x i64]) #0
declare void @__free_Rng(i8*) #0
declare [2 x i64] @__clone_IntArray([2 x i64]) #0
declare void @ar_float_set([2 x i64], i32, float) #0
declare void @unsafe_ar_float_set([2 x i64], i32, float) #0
declare void @buffer_write(i8*, [2 x i64]) #0
declare [2 x i64] @int8_to_str(i8 signext) #0
declare void @free(i8*) #0

define internal void @sieve_op.write.2(i8* %0, %struct.String %1) #0 {
entry:
  call void @sieve__anon_138(i8* %0, %struct.String %1)
  ret void
}

define internal void @sieve_op.writeln.2(i8* %0, %struct.String %1) #0 {
entry:
  call void @sieve__anon_139(i8* %0, %struct.String %1)
  ret void
}

define internal void @sieve_op.write_byte.2(i8* %0, i32 %1) #0 {
entry:
  call void @buffer_write_byte(i8* %0, i32 %1)
  ret void
}

define internal void @sieve_op.write_int.2(i8* %0, i32 %1) #0 {
entry:
  call void @buffer_write_int(i8* %0, i32 %1)
  ret void
}

define internal void @sieve_op.writeln_int.2(i8* %0, i32 %1) #0 {
entry:
  call void @buffer_writeln_int(i8* %0, i32 %1)
  ret void
}

define internal void @sieve_op.write_float.2(i8* %0, float %1) #0 {
entry:
  call void @buffer_write_float(i8* %0, float %1)
  ret void
}

define internal void @sieve_op.writeln_float.2(i8* %0, float %1) #0 {
entry:
  call void @buffer_writeln_float(i8* %0, float %1)
  ret void
}

define internal %struct.String @sieve_op.plus_plus.2(%struct.String %0, %struct.String %1) #0 {
entry:
  %2 = call %struct.String @sieve__anon_140(%struct.String %0, %struct.String %1)
  ret %struct.String %2
}

define internal %struct.String @sieve___mk_String(i32 %0, i8* %1) #0 {
entry:
  %2 = alloca %struct.String
  %3 = getelementptr %struct.String, %struct.String* %2, i32 0, i32 0
  store i32 %0, ptr %3, !tbaa !10
  %4 = getelementptr %struct.String, %struct.String* %2, i32 0, i32 1
  store i8* %1, ptr %4, !tbaa !11
  %5 = load %struct.String, ptr %2
  ret %struct.String %5
}

define internal %struct.IntArray @sieve___mk_IntArray(i32 %0, i32* %1) #0 {
entry:
  %2 = alloca %struct.IntArray
  %3 = getelementptr %struct.IntArray, %struct.IntArray* %2, i32 0, i32 0
  store i32 %0, ptr %3, !tbaa !12
  %4 = getelementptr %struct.IntArray, %struct.IntArray* %2, i32 0, i32 1
  store i32* %1, ptr %4, !tbaa !13
  %5 = load %struct.IntArray, ptr %2
  ret %struct.IntArray %5
}

define internal %struct.StringArray @sieve___mk_StringArray(i32 %0, %struct.String* %1) #0 {
entry:
  %2 = alloca %struct.StringArray
  %3 = getelementptr %struct.StringArray, %struct.StringArray* %2, i32 0, i32 0
  store i32 %0, ptr %3, !tbaa !14
  %4 = getelementptr %struct.StringArray, %struct.StringArray* %2, i32 0, i32 1
  store %struct.String* %1, ptr %4, !tbaa !15
  %5 = load %struct.StringArray, ptr %2
  ret %struct.StringArray %5
}

define internal %struct.FloatArray @sieve___mk_FloatArray(i32 %0, float* %1) #0 {
entry:
  %2 = alloca %struct.FloatArray
  %3 = getelementptr %struct.FloatArray, %struct.FloatArray* %2, i32 0, i32 0
  store i32 %0, ptr %3, !tbaa !16
  %4 = getelementptr %struct.FloatArray, %struct.FloatArray* %2, i32 0, i32 1
  store float* %1, ptr %4, !tbaa !17
  %5 = load %struct.FloatArray, ptr %2
  ret %struct.FloatArray %5
}

define internal void @sieve_init_sieve(%struct.IntArray %0, i32 %1, i32 %2) #0 {
entry:
  %3 = icmp slt i32 %1, %2
  br i1 %3, label %then4, label %else5
then4:
  call void @sieve__anon_141(%struct.IntArray %0, i32 %1, i32 1)
  %7 = add nsw i32 %1, 1
  call void @sieve_init_sieve(%struct.IntArray %0, i32 %7, i32 %2)
  br label %merge6
else5:
  br label %merge6
merge6:
  ret void
}

define internal void @sieve_clear_multiples(%struct.IntArray %0, i32 %1, i32 %2, i32 %3) #0 {
entry:
  %4 = icmp slt i32 %2, %3
  br i1 %4, label %then5, label %else6
then5:
  call void @sieve__anon_141(%struct.IntArray %0, i32 %2, i32 0)
  %8 = add nsw i32 %2, %1
  call void @sieve_clear_multiples(%struct.IntArray %0, i32 %1, i32 %8, i32 %3)
  br label %merge7
else6:
  br label %merge7
merge7:
  ret void
}

define internal i32 @sieve_find_next_prime(%struct.IntArray %0, i32 %1, i32 %2) #0 {
entry:
  %3 = icmp sgt i32 %1, %2
  br i1 %3, label %then4, label %else5
then4:
  br label %merge6
else5:
  %7 = call i32 @sieve__anon_142(%struct.IntArray %0, i32 %1)
  %8 = icmp eq i32 %7, 1
  br i1 %8, label %then9, label %else10
then9:
  br label %merge11
else10:
  %12 = add nsw i32 %1, 1
  %13 = call i32 @sieve_find_next_prime(%struct.IntArray %0, i32 %12, i32 %2)
  br label %merge11
merge11:
  %14 = phi i32 [ %1, %then9 ], [ %13, %else10 ]
  br label %merge6
merge6:
  %15 = phi i32 [ 0, %then4 ], [ %14, %merge11 ]
  ret i32 %15
}

define internal void @sieve_sieve_loop(%struct.IntArray %0, i32 %1, i32 %2, i32 %3) #0 {
entry:
  %4 = icmp sle i32 %1, %2
  br i1 %4, label %then5, label %else6
then5:
  %8 = sdiv i32 %1, 2
  %9 = sdiv i32 %2, 2
  %10 = call i32 @sieve_find_next_prime(%struct.IntArray %0, i32 %8, i32 %9)
  %11 = icmp ne i32 %10, 0
  br i1 %11, label %then12, label %else13
then12:
  %15 = mul nsw i32 %10, 2
  %16 = add nsw i32 %15, 1
  %17 = mul nsw i32 %16, %16
  %18 = sdiv i32 %17, 2
  call void @sieve_clear_multiples(%struct.IntArray %0, i32 %16, i32 %18, i32 %3)
  %19 = add nsw i32 %16, 2
  call void @sieve_sieve_loop(%struct.IntArray %0, i32 %19, i32 %2, i32 %3)
  br label %merge14
else13:
  br label %merge14
merge14:
  br label %merge7
else6:
  br label %merge7
merge7:
  ret void
}

define internal i32 @sieve_count_loop(%struct.IntArray %0, i32 %1, i32 %2, i32 %3) #0 {
entry:
  %4 = icmp slt i32 %1, %2
  br i1 %4, label %then5, label %else6
then5:
  %8 = call i32 @sieve__anon_142(%struct.IntArray %0, i32 %1)
  %9 = add nsw i32 %1, 1
  %10 = add nsw i32 %3, %8
  %11 = call i32 @sieve_count_loop(%struct.IntArray %0, i32 %9, i32 %2, i32 %10)
  br label %merge7
else6:
  br label %merge7
merge7:
  %12 = phi i32 [ %11, %then5 ], [ %3, %else6 ]
  ret i32 %12
}

define internal i32 @sieve_count_primes(%struct.IntArray %0, i32 %1) #0 {
entry:
  %2 = call i32 @sieve_count_loop(%struct.IntArray %0, i32 0, i32 %1, i32 1)
  ret i32 %2
}

define internal i32 @sieve_isqrt(i32 %0, i32 %1) #0 {
entry:
  %2 = sdiv i32 %0, %1
  %3 = add nsw i32 %1, %2
  %4 = sdiv i32 %3, 2
  %5 = icmp slt i32 %4, %1
  br i1 %5, label %then6, label %else7
then6:
  %9 = call i32 @sieve_isqrt(i32 %0, i32 %4)
  br label %merge8
else7:
  br label %merge8
merge8:
  %10 = phi i32 [ %9, %then6 ], [ %1, %else7 ]
  ret i32 %10
}

define internal i32 @sieve_run_sieve(i32 %0) #0 {
entry:
  %1 = add nsw i32 %0, 1
  %2 = sdiv i32 %1, 2
  %3 = call %struct.IntArray @sieve__anon_143(i32 %2)
  call void @sieve_init_sieve(%struct.IntArray %3, i32 0, i32 %2)
  call void @sieve__anon_144(%struct.IntArray %3, i32 0, i32 0)
  %4 = sdiv i32 %0, 2
  %5 = call i32 @sieve_isqrt(i32 %0, i32 %4)
  call void @sieve_sieve_loop(%struct.IntArray %3, i32 3, i32 %5, i32 %2)
  %6 = call i32 @sieve_count_primes(%struct.IntArray %3, i32 %2)
  call void @sieve__anon_145(%struct.IntArray %3)
  ret i32 %6
}

define i32 @sieve_main(%struct.StringArray %0) #0 {
entry:
  %1 = call i32 @sieve__anon_146(%struct.StringArray %0)
  %2 = icmp sgt i32 %1, 0
  br i1 %2, label %then3, label %else4
then3:
  %6 = call %struct.String @sieve__anon_147(%struct.StringArray %0, i32 0)
  %7 = call i32 @sieve__anon_148(%struct.String %6)
  br label %merge5
else4:
  br label %merge5
merge5:
  %8 = phi i32 [ %7, %then3 ], [ 10000000, %else4 ]
  %9 = icmp sgt i32 %1, 1
  %10 = icmp slt i32 %8, 2
  %11 = or i1 %9, %10
  %12 = icmp sgt i32 %8, 10000000
  %13 = or i1 %11, %12
  br i1 %13, label %then14, label %else15
then14:
  %17 = getelementptr [43 x i8], [43 x i8]* @str.0, i64 0, i64 0
  %18 = insertvalue %struct.String undef, i32 43, 0
  %19 = insertvalue %struct.String %18, ptr %17, 1
  call void @sieve__anon_149(%struct.String %19)
  br label %merge16
else15:
  %20 = call i32 @sieve_run_sieve(i32 %8)
  %21 = getelementptr [14 x i8], [14 x i8]* @str.1, i64 0, i64 0
  %22 = insertvalue %struct.String undef, i32 14, 0
  %23 = insertvalue %struct.String %22, ptr %21, 1
  %24 = call %struct.String @sieve__anon_150(i32 %20)
  %25 = call %struct.String @sieve_op.plus_plus.2(%struct.String %23, %struct.String %24)
  call void @sieve__anon_151(%struct.String %24)
  call void @sieve__anon_149(%struct.String %25)
  call void @sieve__anon_151(%struct.String %25)
  br label %merge16
merge16:
  %26 = phi i32 [ 1, %then14 ], [ 0, %else15 ]
  ret i32 %26
}

define internal %struct.String @sieve___instance_126_op.caret.1(%struct.String %0) #0 {
entry:
  %1 = call %struct.String @sieve__anon_152(%struct.String %0)
  ret %struct.String %1
}

define internal i8* @sieve___instance_127_op.caret.1(i8* %0) #0 {
entry:
  %1 = call i8* @__clone_Buffer(i8* %0)
  ret i8* %1
}

define internal i8* @sieve___instance_128_op.caret.1(i8* %0) #0 {
entry:
  %1 = call i8* @__clone_Rng(i8* %0)
  ret i8* %1
}

define internal %struct.IntArray @sieve___instance_129_op.caret.1(%struct.IntArray %0) #0 {
entry:
  %1 = call %struct.IntArray @sieve__anon_153(%struct.IntArray %0)
  ret %struct.IntArray %1
}

define internal %struct.StringArray @sieve___instance_130_op.caret.1(%struct.StringArray %0) #0 {
entry:
  %1 = call %struct.StringArray @sieve__anon_154(%struct.StringArray %0)
  ret %struct.StringArray %1
}

define internal %struct.FloatArray @sieve___instance_131_op.caret.1(%struct.FloatArray %0) #0 {
entry:
  %1 = call %struct.FloatArray @sieve__anon_155(%struct.FloatArray %0)
  ret %struct.FloatArray %1
}

define internal void @sieve___free_closure(ptr %0) #0 {
entry:
  %1 = icmp eq ptr %0, null
  br i1 %1, label %closure_free_1_end, label %closure_free_1_dtor
closure_free_1_dtor:
  %2 = load ptr, ptr %0
  call void %2(ptr %0)
  br label %closure_free_1_end
closure_free_1_end:
  ret void
}

define i32 @main(i32 %0, ptr %1) #0 {
entry:
  %2 = call %struct.StringArray @sieve__anon_156(i32 %0, ptr %1)
  %3 = call i32 @sieve_main(%struct.StringArray %2)
  call void @mml_sys_flush()
  call void @sieve__anon_157(%struct.StringArray %2)
  ret i32 %3
}

define internal void @sieve__anon_138(i8* %0, %struct.String %1) inlinehint #0 {
entry:
  %2 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %2, align 8
  store %struct.String %1, ptr %2
  %3 = load [2 x i64], ptr %2, align 1
  call void @buffer_write(i8* %0, [2 x i64] %3)
  ret void
}
define internal void @sieve__anon_139(i8* %0, %struct.String %1) inlinehint #0 {
entry:
  %2 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %2, align 8
  store %struct.String %1, ptr %2
  %3 = load [2 x i64], ptr %2, align 1
  call void @buffer_writeln(i8* %0, [2 x i64] %3)
  ret void
}
define internal %struct.String @sieve__anon_140(%struct.String %0, %struct.String %1) inlinehint #0 {
entry:
  %2 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %2, align 8
  store %struct.String %0, ptr %2
  %3 = load [2 x i64], ptr %2, align 1
  %4 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %4, align 8
  store %struct.String %1, ptr %4
  %5 = load [2 x i64], ptr %4, align 1
  %6 = call [2 x i64] @concat([2 x i64] %3, [2 x i64] %5)
  %7 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %7, align 8
  store [2 x i64] %6, ptr %7, align 1
  %8 = load %struct.String, ptr %7
  ret %struct.String %8
}
define internal void @sieve__anon_141(%struct.IntArray %0, i32 %1, i32 %2) inlinehint #0 {
entry:
  %3 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %3, align 8
  store %struct.IntArray %0, ptr %3
  %4 = load [2 x i64], ptr %3, align 1
  call void @unsafe_ar_int_set([2 x i64] %4, i32 %1, i32 %2)
  ret void
}
define internal i32 @sieve__anon_142(%struct.IntArray %0, i32 %1) inlinehint #0 {
entry:
  %2 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %2, align 8
  store %struct.IntArray %0, ptr %2
  %3 = load [2 x i64], ptr %2, align 1
  %4 = call i32 @unsafe_ar_int_get([2 x i64] %3, i32 %1)
  ret i32 %4
}
define internal %struct.IntArray @sieve__anon_143(i32 %0) inlinehint #0 {
entry:
  %1 = call [2 x i64] @ar_int_new(i32 %0)
  %2 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %2, align 8
  store [2 x i64] %1, ptr %2, align 1
  %3 = load %struct.IntArray, ptr %2
  ret %struct.IntArray %3
}
define internal void @sieve__anon_144(%struct.IntArray %0, i32 %1, i32 %2) inlinehint #0 {
entry:
  %3 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %3, align 8
  store %struct.IntArray %0, ptr %3
  %4 = load [2 x i64], ptr %3, align 1
  call void @ar_int_set([2 x i64] %4, i32 %1, i32 %2)
  ret void
}
define internal void @sieve__anon_145(%struct.IntArray %0) inlinehint #0 {
entry:
  %1 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %1, align 8
  store %struct.IntArray %0, ptr %1
  %2 = load [2 x i64], ptr %1, align 1
  call void @__free_IntArray([2 x i64] %2)
  ret void
}
define internal i32 @sieve__anon_146(%struct.StringArray %0) inlinehint #0 {
entry:
  %1 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %1, align 8
  store %struct.StringArray %0, ptr %1
  %2 = load [2 x i64], ptr %1, align 1
  %3 = call i32 @ar_str_len([2 x i64] %2)
  ret i32 %3
}
define internal %struct.String @sieve__anon_147(%struct.StringArray %0, i32 %1) inlinehint #0 {
entry:
  %2 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %2, align 8
  store %struct.StringArray %0, ptr %2
  %3 = load [2 x i64], ptr %2, align 1
  %4 = call [2 x i64] @ar_str_get([2 x i64] %3, i32 %1)
  %5 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %5, align 8
  store [2 x i64] %4, ptr %5, align 1
  %6 = load %struct.String, ptr %5
  ret %struct.String %6
}
define internal i32 @sieve__anon_148(%struct.String %0) inlinehint #0 {
entry:
  %1 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %1, align 8
  store %struct.String %0, ptr %1
  %2 = load [2 x i64], ptr %1, align 1
  %3 = call i32 @str_to_int([2 x i64] %2)
  ret i32 %3
}
define internal void @sieve__anon_149(%struct.String %0) inlinehint #0 {
entry:
  %1 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %1, align 8
  store %struct.String %0, ptr %1
  %2 = load [2 x i64], ptr %1, align 1
  call void @println([2 x i64] %2)
  ret void
}
define internal %struct.String @sieve__anon_150(i32 %0) inlinehint #0 {
entry:
  %1 = call [2 x i64] @int_to_str(i32 %0)
  %2 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %2, align 8
  store [2 x i64] %1, ptr %2, align 1
  %3 = load %struct.String, ptr %2
  ret %struct.String %3
}
define internal void @sieve__anon_151(%struct.String %0) inlinehint #0 {
entry:
  %1 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %1, align 8
  store %struct.String %0, ptr %1
  %2 = load [2 x i64], ptr %1, align 1
  call void @__free_String([2 x i64] %2)
  ret void
}
define internal %struct.String @sieve__anon_152(%struct.String %0) inlinehint #0 {
entry:
  %1 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %1, align 8
  store %struct.String %0, ptr %1
  %2 = load [2 x i64], ptr %1, align 1
  %3 = call [2 x i64] @__clone_String([2 x i64] %2)
  %4 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %4, align 8
  store [2 x i64] %3, ptr %4, align 1
  %5 = load %struct.String, ptr %4
  ret %struct.String %5
}
define internal %struct.IntArray @sieve__anon_153(%struct.IntArray %0) inlinehint #0 {
entry:
  %1 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %1, align 8
  store %struct.IntArray %0, ptr %1
  %2 = load [2 x i64], ptr %1, align 1
  %3 = call [2 x i64] @__clone_IntArray([2 x i64] %2)
  %4 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %4, align 8
  store [2 x i64] %3, ptr %4, align 1
  %5 = load %struct.IntArray, ptr %4
  ret %struct.IntArray %5
}
define internal %struct.StringArray @sieve__anon_154(%struct.StringArray %0) inlinehint #0 {
entry:
  %1 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %1, align 8
  store %struct.StringArray %0, ptr %1
  %2 = load [2 x i64], ptr %1, align 1
  %3 = call [2 x i64] @__clone_StringArray([2 x i64] %2)
  %4 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %4, align 8
  store [2 x i64] %3, ptr %4, align 1
  %5 = load %struct.StringArray, ptr %4
  ret %struct.StringArray %5
}
define internal %struct.FloatArray @sieve__anon_155(%struct.FloatArray %0) inlinehint #0 {
entry:
  %1 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %1, align 8
  store %struct.FloatArray %0, ptr %1
  %2 = load [2 x i64], ptr %1, align 1
  %3 = call [2 x i64] @__clone_FloatArray([2 x i64] %2)
  %4 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %4, align 8
  store [2 x i64] %3, ptr %4, align 1
  %5 = load %struct.FloatArray, ptr %4
  ret %struct.FloatArray %5
}
define internal %struct.StringArray @sieve__anon_156(i32 %0, ptr %1) inlinehint #0 {
entry:
  %2 = call [2 x i64] @mml_args_to_array(i32 %0, ptr %1)
  %3 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %3, align 8
  store [2 x i64] %2, ptr %3, align 1
  %4 = load %struct.StringArray, ptr %3
  ret %struct.StringArray %4
}
define internal void @sieve__anon_157(%struct.StringArray %0) inlinehint #0 {
entry:
  %1 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %1, align 8
  store %struct.StringArray %0, ptr %1
  %2 = load [2 x i64], ptr %1, align 1
  call void @__free_StringArray([2 x i64] %2)
  ret void
}

attributes #0 = { "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #1 = { inlinehint "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }

; TBAA Metadata
!0 = !{!"MML TBAA Root"}
!1 = !{!"Int32", !0, i64 0}
!2 = !{!"CharPtr", !0, i64 0}
!3 = !{!"String", !1, i64 0, !2, i64 8}
!4 = !{!"Int32Ptr", !0, i64 0}
!5 = !{!"IntArray", !1, i64 0, !4, i64 8}
!6 = !{!"StringPtr", !0, i64 0}
!7 = !{!"StringArray", !1, i64 0, !6, i64 8}
!8 = !{!"FloatPtr", !0, i64 0}
!9 = !{!"FloatArray", !1, i64 0, !8, i64 8}
!10 = !{!3, !1, i64 0}
!11 = !{!3, !2, i64 8}
!12 = !{!5, !1, i64 0}
!13 = !{!5, !4, i64 8}
!14 = !{!7, !1, i64 0}
!15 = !{!7, !6, i64 8}
!16 = !{!9, !1, i64 0}
!17 = !{!9, !8, i64 8}
