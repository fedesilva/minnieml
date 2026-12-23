; ModuleID = 'MatMulOptNested'
target triple = "arm64-apple-macosx"
target datalayout = "e-m:o-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-n32:64-S128-Fn32"

; Native type definitions
%struct.__closure_env_3 = type { i32, i32, i32, %struct.IntArray, %struct.IntArray, i32 }
%struct.__closure_env_4 = type { i32, %struct.IntArray }
%struct.__closure_env_1 = type { i32, %struct.IntArray, %struct.IntArray, %struct.IntArray }
%struct.__closure_env_5 = type { i32, %struct.IntArray }
%struct.__closure_env_2 = type { i32, i32, %struct.IntArray, %struct.IntArray, %struct.IntArray }
%struct.StringArray = type { i32, %struct.String* }
%struct.__closure_env_0 = type { i32, %struct.IntArray }
%struct.IntArray = type { i32, i32* }
%struct.FloatArray = type { i32, float* }
%struct.String = type { i32, i8* }

; String constants
@str.0 = private constant [16 x i8] c"Trace Checksum: ", align 1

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

define internal void @matmuloptnested_op.write.2(i8* %0, %struct.String %1) #0 {
entry:
  call void @matmuloptnested__anon_139(i8* %0, %struct.String %1)
  ret void
}

define internal void @matmuloptnested_op.writeln.2(i8* %0, %struct.String %1) #0 {
entry:
  call void @matmuloptnested__anon_140(i8* %0, %struct.String %1)
  ret void
}

define internal void @matmuloptnested_op.write_byte.2(i8* %0, i32 %1) #0 {
entry:
  call void @buffer_write_byte(i8* %0, i32 %1)
  ret void
}

define internal void @matmuloptnested_op.write_int.2(i8* %0, i32 %1) #0 {
entry:
  call void @buffer_write_int(i8* %0, i32 %1)
  ret void
}

define internal void @matmuloptnested_op.writeln_int.2(i8* %0, i32 %1) #0 {
entry:
  call void @buffer_writeln_int(i8* %0, i32 %1)
  ret void
}

define internal void @matmuloptnested_op.write_float.2(i8* %0, float %1) #0 {
entry:
  call void @buffer_write_float(i8* %0, float %1)
  ret void
}

define internal void @matmuloptnested_op.writeln_float.2(i8* %0, float %1) #0 {
entry:
  call void @buffer_writeln_float(i8* %0, float %1)
  ret void
}

define internal %struct.String @matmuloptnested_op.plus_plus.2(%struct.String %0, %struct.String %1) #0 {
entry:
  %2 = call %struct.String @matmuloptnested__anon_141(%struct.String %0, %struct.String %1)
  ret %struct.String %2
}

define internal %struct.String @matmuloptnested___mk_String(i32 %0, i8* %1) #0 {
entry:
  %2 = alloca %struct.String
  %3 = getelementptr %struct.String, %struct.String* %2, i32 0, i32 0
  store i32 %0, ptr %3, !tbaa !18
  %4 = getelementptr %struct.String, %struct.String* %2, i32 0, i32 1
  store i8* %1, ptr %4, !tbaa !19
  %5 = load %struct.String, ptr %2
  ret %struct.String %5
}

define internal %struct.IntArray @matmuloptnested___mk_IntArray(i32 %0, i32* %1) #0 {
entry:
  %2 = alloca %struct.IntArray
  %3 = getelementptr %struct.IntArray, %struct.IntArray* %2, i32 0, i32 0
  store i32 %0, ptr %3, !tbaa !20
  %4 = getelementptr %struct.IntArray, %struct.IntArray* %2, i32 0, i32 1
  store i32* %1, ptr %4, !tbaa !21
  %5 = load %struct.IntArray, ptr %2
  ret %struct.IntArray %5
}

define internal %struct.StringArray @matmuloptnested___mk_StringArray(i32 %0, %struct.String* %1) #0 {
entry:
  %2 = alloca %struct.StringArray
  %3 = getelementptr %struct.StringArray, %struct.StringArray* %2, i32 0, i32 0
  store i32 %0, ptr %3, !tbaa !22
  %4 = getelementptr %struct.StringArray, %struct.StringArray* %2, i32 0, i32 1
  store %struct.String* %1, ptr %4, !tbaa !23
  %5 = load %struct.StringArray, ptr %2
  ret %struct.StringArray %5
}

define internal %struct.FloatArray @matmuloptnested___mk_FloatArray(i32 %0, float* %1) #0 {
entry:
  %2 = alloca %struct.FloatArray
  %3 = getelementptr %struct.FloatArray, %struct.FloatArray* %2, i32 0, i32 0
  store i32 %0, ptr %3, !tbaa !24
  %4 = getelementptr %struct.FloatArray, %struct.FloatArray* %2, i32 0, i32 1
  store float* %1, ptr %4, !tbaa !25
  %5 = load %struct.FloatArray, ptr %2
  ret %struct.FloatArray %5
}

define internal void @matmuloptnested_fill_matrix(%struct.IntArray %0, i32 %1, i32 %2) #0 {
entry:
  %3 = mul nsw i32 %1, %1
  %4 = alloca %struct.__closure_env_0
  %5 = getelementptr %struct.__closure_env_0, ptr %4, i32 0, i32 0
  store i32 %3, ptr %5, !tbaa !26
  %6 = getelementptr %struct.__closure_env_0, ptr %4, i32 0, i32 1
  store %struct.IntArray %0, ptr %6, !tbaa !27
  %7 = insertvalue { ptr, ptr } undef, ptr @matmuloptnested_fill_matrix_loop_89, 0
  %8 = insertvalue { ptr, ptr } %7, ptr %4, 1
  %9 = extractvalue { ptr, ptr } %8, 1
  call void @matmuloptnested_fill_matrix_loop_89(i32 0, i32 %2, ptr %9)
  ret void
}

define internal void @matmuloptnested_mat_mul(%struct.IntArray %0, %struct.IntArray %1, %struct.IntArray %2, i32 %3) #0 {
entry:
  %4 = mul nsw i32 %3, %3
  %5 = alloca %struct.__closure_env_4
  %6 = getelementptr %struct.__closure_env_4, ptr %5, i32 0, i32 0
  store i32 %4, ptr %6, !tbaa !28
  %7 = getelementptr %struct.__closure_env_4, ptr %5, i32 0, i32 1
  store %struct.IntArray %2, ptr %7, !tbaa !29
  %8 = insertvalue { ptr, ptr } undef, ptr @matmuloptnested_zero_matrix_loop_91, 0
  %9 = insertvalue { ptr, ptr } %8, ptr %5, 1
  %10 = alloca %struct.__closure_env_1
  %11 = getelementptr %struct.__closure_env_1, ptr %10, i32 0, i32 0
  store i32 %3, ptr %11, !tbaa !30
  %12 = getelementptr %struct.__closure_env_1, ptr %10, i32 0, i32 1
  store %struct.IntArray %0, ptr %12, !tbaa !31
  %13 = getelementptr %struct.__closure_env_1, ptr %10, i32 0, i32 2
  store %struct.IntArray %1, ptr %13, !tbaa !32
  %14 = getelementptr %struct.__closure_env_1, ptr %10, i32 0, i32 3
  store %struct.IntArray %2, ptr %14, !tbaa !33
  %15 = insertvalue { ptr, ptr } undef, ptr @matmuloptnested_mat_mul_i_92, 0
  %16 = insertvalue { ptr, ptr } %15, ptr %10, 1
  %17 = extractvalue { ptr, ptr } %9, 1
  call void @matmuloptnested_zero_matrix_loop_91(i32 0, ptr %17)
  %18 = extractvalue { ptr, ptr } %16, 1
  call void @matmuloptnested_mat_mul_i_92(i32 0, ptr %18)
  ret void
}

define internal i32 @matmuloptnested_trace(%struct.IntArray %0, i32 %1) #0 {
entry:
  %2 = alloca %struct.__closure_env_5
  %3 = getelementptr %struct.__closure_env_5, ptr %2, i32 0, i32 0
  store i32 %1, ptr %3, !tbaa !45
  %4 = getelementptr %struct.__closure_env_5, ptr %2, i32 0, i32 1
  store %struct.IntArray %0, ptr %4, !tbaa !46
  %5 = insertvalue { ptr, ptr } undef, ptr @matmuloptnested_trace_loop_96, 0
  %6 = insertvalue { ptr, ptr } %5, ptr %2, 1
  %7 = extractvalue { ptr, ptr } %6, 1
  %8 = call i32 @matmuloptnested_trace_loop_96(i32 0, i32 0, ptr %7)
  ret i32 %8
}

define void @matmuloptnested_main() #0 {
entry:
  %0 = mul nsw i32 500, 500
  %1 = call %struct.IntArray @matmuloptnested__anon_150(i32 %0)
  %2 = mul nsw i32 500, 500
  %3 = call %struct.IntArray @matmuloptnested__anon_150(i32 %2)
  %4 = mul nsw i32 500, 500
  %5 = call %struct.IntArray @matmuloptnested__anon_150(i32 %4)
  call void @matmuloptnested_fill_matrix(%struct.IntArray %1, i32 500, i32 42)
  call void @matmuloptnested_fill_matrix(%struct.IntArray %3, i32 500, i32 1337)
  call void @matmuloptnested_mat_mul(%struct.IntArray %1, %struct.IntArray %3, %struct.IntArray %5, i32 500)
  %6 = call i32 @matmuloptnested_trace(%struct.IntArray %5, i32 500)
  %7 = getelementptr [16 x i8], [16 x i8]* @str.0, i64 0, i64 0
  %8 = insertvalue %struct.String undef, i32 16, 0
  %9 = insertvalue %struct.String %8, ptr %7, 1
  %10 = call %struct.String @matmuloptnested__anon_151(i32 %6)
  %11 = call %struct.String @matmuloptnested_op.plus_plus.2(%struct.String %9, %struct.String %10)
  call void @matmuloptnested__anon_152(%struct.String %10)
  call void @matmuloptnested__anon_153(%struct.String %11)
  call void @matmuloptnested__anon_152(%struct.String %11)
  call void @matmuloptnested__anon_154(%struct.IntArray %5)
  call void @matmuloptnested__anon_154(%struct.IntArray %3)
  call void @matmuloptnested__anon_154(%struct.IntArray %1)
  ret void
}

define internal %struct.String @matmuloptnested___instance_121_op.caret.1(%struct.String %0) #0 {
entry:
  %1 = call %struct.String @matmuloptnested__anon_155(%struct.String %0)
  ret %struct.String %1
}

define internal i8* @matmuloptnested___instance_122_op.caret.1(i8* %0) #0 {
entry:
  %1 = call i8* @__clone_Buffer(i8* %0)
  ret i8* %1
}

define internal i8* @matmuloptnested___instance_123_op.caret.1(i8* %0) #0 {
entry:
  %1 = call i8* @__clone_Rng(i8* %0)
  ret i8* %1
}

define internal %struct.IntArray @matmuloptnested___instance_124_op.caret.1(%struct.IntArray %0) #0 {
entry:
  %1 = call %struct.IntArray @matmuloptnested__anon_156(%struct.IntArray %0)
  ret %struct.IntArray %1
}

define internal %struct.StringArray @matmuloptnested___instance_125_op.caret.1(%struct.StringArray %0) #0 {
entry:
  %1 = call %struct.StringArray @matmuloptnested__anon_157(%struct.StringArray %0)
  ret %struct.StringArray %1
}

define internal %struct.FloatArray @matmuloptnested___instance_126_op.caret.1(%struct.FloatArray %0) #0 {
entry:
  %1 = call %struct.FloatArray @matmuloptnested__anon_158(%struct.FloatArray %0)
  ret %struct.FloatArray %1
}

define internal void @matmuloptnested___free_closure(ptr %0) #0 {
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
  call void @matmuloptnested_main()
  call void @mml_sys_flush()
  ret i32 0
}

define internal void @matmuloptnested__anon_139(i8* %0, %struct.String %1) inlinehint #0 {
entry:
  %2 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %2, align 8
  store %struct.String %1, ptr %2
  %3 = load [2 x i64], ptr %2, align 1
  call void @buffer_write(i8* %0, [2 x i64] %3)
  ret void
}
define internal void @matmuloptnested__anon_140(i8* %0, %struct.String %1) inlinehint #0 {
entry:
  %2 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %2, align 8
  store %struct.String %1, ptr %2
  %3 = load [2 x i64], ptr %2, align 1
  call void @buffer_writeln(i8* %0, [2 x i64] %3)
  ret void
}
define internal %struct.String @matmuloptnested__anon_141(%struct.String %0, %struct.String %1) inlinehint #0 {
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
define internal void @matmuloptnested__anon_143(%struct.IntArray %0, i32 %1, i32 %2) inlinehint #0 {
entry:
  %3 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %3, align 8
  store %struct.IntArray %0, ptr %3
  %4 = load [2 x i64], ptr %3, align 1
  call void @unsafe_ar_int_set([2 x i64] %4, i32 %1, i32 %2)
  ret void
}
define internal void @matmuloptnested_fill_matrix_loop_89(i32 %0, i32 %1, ptr align 8 dereferenceable(24) %2) #0 {
entry:
  %3 = getelementptr %struct.__closure_env_0, ptr %2, i32 0, i32 0
  %4 = load i32, ptr %3, !tbaa !26
  %5 = getelementptr %struct.__closure_env_0, ptr %2, i32 0, i32 1
  %6 = load %struct.IntArray, ptr %5, !tbaa !27
  br label %loop.header
loop.header:
  %7 = phi i32 [ %0, %entry ], [ %18, %tailrec.then.12 ]
  %8 = phi i32 [ %1, %entry ], [ %15, %tailrec.then.12 ]
  %9 = insertvalue { ptr, ptr } undef, ptr @matmuloptnested_fill_matrix_loop_89, 0
  %10 = insertvalue { ptr, ptr } %9, ptr %2, 1
  %11 = icmp slt i32 %7, %4
  br i1 %11, label %tailrec.then.12, label %tailrec.else.12
tailrec.then.12:
  %13 = mul nsw i32 %8, 25173
  %14 = add nsw i32 %13, 13849
  %15 = srem i32 %14, 65536
  %16 = srem i32 %15, 100
  %17 = sub i32 %16, 50
  call void @matmuloptnested__anon_143(%struct.IntArray %6, i32 %7, i32 %17)
  %18 = add nsw i32 %7, 1
  br label %loop.header
tailrec.else.12:
  ret void
}

define internal void @matmuloptnested_zero_matrix_loop_91(i32 %0, ptr align 8 dereferenceable(24) %1) #0 {
entry:
  %2 = getelementptr %struct.__closure_env_4, ptr %1, i32 0, i32 0
  %3 = load i32, ptr %2, !tbaa !28
  %4 = getelementptr %struct.__closure_env_4, ptr %1, i32 0, i32 1
  %5 = load %struct.IntArray, ptr %4, !tbaa !29
  br label %loop.header
loop.header:
  %6 = phi i32 [ %0, %entry ], [ %11, %tailrec.then.10 ]
  %7 = insertvalue { ptr, ptr } undef, ptr @matmuloptnested_zero_matrix_loop_91, 0
  %8 = insertvalue { ptr, ptr } %7, ptr %1, 1
  %9 = icmp slt i32 %6, %3
  br i1 %9, label %tailrec.then.10, label %tailrec.else.10
tailrec.then.10:
  call void @matmuloptnested__anon_143(%struct.IntArray %5, i32 %6, i32 0)
  %11 = add nsw i32 %6, 1
  br label %loop.header
tailrec.else.10:
  ret void
}

define internal i32 @matmuloptnested__anon_147(%struct.IntArray %0, i32 %1) inlinehint #0 {
entry:
  %2 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %2, align 8
  store %struct.IntArray %0, ptr %2
  %3 = load [2 x i64], ptr %2, align 1
  %4 = call i32 @unsafe_ar_int_get([2 x i64] %3, i32 %1)
  ret i32 %4
}
define internal void @matmuloptnested_mat_mul_j_94(i32 %0, ptr align 8 dereferenceable(56) %1) #0 {
entry:
  %2 = getelementptr %struct.__closure_env_3, ptr %1, i32 0, i32 0
  %3 = load i32, ptr %2, !tbaa !39
  %4 = getelementptr %struct.__closure_env_3, ptr %1, i32 0, i32 1
  %5 = load i32, ptr %4, !tbaa !40
  %6 = getelementptr %struct.__closure_env_3, ptr %1, i32 0, i32 2
  %7 = load i32, ptr %6, !tbaa !41
  %8 = getelementptr %struct.__closure_env_3, ptr %1, i32 0, i32 3
  %9 = load %struct.IntArray, ptr %8, !tbaa !42
  %10 = getelementptr %struct.__closure_env_3, ptr %1, i32 0, i32 4
  %11 = load %struct.IntArray, ptr %10, !tbaa !43
  %12 = getelementptr %struct.__closure_env_3, ptr %1, i32 0, i32 5
  %13 = load i32, ptr %12, !tbaa !44
  br label %loop.header
loop.header:
  %14 = phi i32 [ %0, %entry ], [ %27, %tailrec.then.18 ]
  %15 = insertvalue { ptr, ptr } undef, ptr @matmuloptnested_mat_mul_j_94, 0
  %16 = insertvalue { ptr, ptr } %15, ptr %1, 1
  %17 = icmp slt i32 %14, %3
  br i1 %17, label %tailrec.then.18, label %tailrec.else.18
tailrec.then.18:
  %19 = mul nsw i32 %5, %3
  %20 = add nsw i32 %19, %14
  %21 = mul nsw i32 %7, %3
  %22 = add nsw i32 %21, %14
  %23 = call i32 @matmuloptnested__anon_147(%struct.IntArray %9, i32 %22)
  %24 = call i32 @matmuloptnested__anon_147(%struct.IntArray %11, i32 %20)
  %25 = mul nsw i32 %13, %23
  %26 = add nsw i32 %24, %25
  call void @matmuloptnested__anon_143(%struct.IntArray %11, i32 %20, i32 %26)
  %27 = add nsw i32 %14, 1
  br label %loop.header
tailrec.else.18:
  ret void
}

define internal void @matmuloptnested_mat_mul_k_93(i32 %0, ptr align 8 dereferenceable(56) %1) #0 {
entry:
  %closure.env.20 = alloca %struct.__closure_env_3
  %2 = getelementptr %struct.__closure_env_2, ptr %1, i32 0, i32 0
  %3 = load i32, ptr %2, !tbaa !34
  %4 = getelementptr %struct.__closure_env_2, ptr %1, i32 0, i32 1
  %5 = load i32, ptr %4, !tbaa !35
  %6 = getelementptr %struct.__closure_env_2, ptr %1, i32 0, i32 2
  %7 = load %struct.IntArray, ptr %6, !tbaa !36
  %8 = getelementptr %struct.__closure_env_2, ptr %1, i32 0, i32 3
  %9 = load %struct.IntArray, ptr %8, !tbaa !37
  %10 = getelementptr %struct.__closure_env_2, ptr %1, i32 0, i32 4
  %11 = load %struct.IntArray, ptr %10, !tbaa !38
  br label %loop.header
loop.header:
  %12 = phi i32 [ %0, %entry ], [ %30, %tailrec.then.16 ]
  %13 = insertvalue { ptr, ptr } undef, ptr @matmuloptnested_mat_mul_k_93, 0
  %14 = insertvalue { ptr, ptr } %13, ptr %1, 1
  %15 = icmp slt i32 %12, %3
  br i1 %15, label %tailrec.then.16, label %tailrec.else.16
tailrec.then.16:
  %17 = mul nsw i32 %5, %3
  %18 = add nsw i32 %17, %12
  %19 = call i32 @matmuloptnested__anon_147(%struct.IntArray %7, i32 %18)
  %21 = getelementptr %struct.__closure_env_3, ptr %closure.env.20, i32 0, i32 0
  store i32 %3, ptr %21, !tbaa !39
  %22 = getelementptr %struct.__closure_env_3, ptr %closure.env.20, i32 0, i32 1
  store i32 %5, ptr %22, !tbaa !40
  %23 = getelementptr %struct.__closure_env_3, ptr %closure.env.20, i32 0, i32 2
  store i32 %12, ptr %23, !tbaa !41
  %24 = getelementptr %struct.__closure_env_3, ptr %closure.env.20, i32 0, i32 3
  store %struct.IntArray %9, ptr %24, !tbaa !42
  %25 = getelementptr %struct.__closure_env_3, ptr %closure.env.20, i32 0, i32 4
  store %struct.IntArray %11, ptr %25, !tbaa !43
  %26 = getelementptr %struct.__closure_env_3, ptr %closure.env.20, i32 0, i32 5
  store i32 %19, ptr %26, !tbaa !44
  %27 = insertvalue { ptr, ptr } undef, ptr @matmuloptnested_mat_mul_j_94, 0
  %28 = insertvalue { ptr, ptr } %27, ptr %closure.env.20, 1
  %29 = extractvalue { ptr, ptr } %28, 1
  call void @matmuloptnested_mat_mul_j_94(i32 0, ptr %29)
  %30 = add nsw i32 %12, 1
  br label %loop.header
tailrec.else.16:
  ret void
}

define internal void @matmuloptnested_mat_mul_i_92(i32 %0, ptr align 8 dereferenceable(56) %1) #0 {
entry:
  %closure.env.13 = alloca %struct.__closure_env_2
  %2 = getelementptr %struct.__closure_env_1, ptr %1, i32 0, i32 0
  %3 = load i32, ptr %2, !tbaa !30
  %4 = getelementptr %struct.__closure_env_1, ptr %1, i32 0, i32 1
  %5 = load %struct.IntArray, ptr %4, !tbaa !31
  %6 = getelementptr %struct.__closure_env_1, ptr %1, i32 0, i32 2
  %7 = load %struct.IntArray, ptr %6, !tbaa !32
  %8 = getelementptr %struct.__closure_env_1, ptr %1, i32 0, i32 3
  %9 = load %struct.IntArray, ptr %8, !tbaa !33
  br label %loop.header
loop.header:
  %10 = phi i32 [ %0, %entry ], [ %24, %tailrec.then.22 ]
  %11 = insertvalue { ptr, ptr } undef, ptr @matmuloptnested_mat_mul_i_92, 0
  %12 = insertvalue { ptr, ptr } %11, ptr %1, 1
  %14 = getelementptr %struct.__closure_env_2, ptr %closure.env.13, i32 0, i32 0
  store i32 %3, ptr %14, !tbaa !34
  %15 = getelementptr %struct.__closure_env_2, ptr %closure.env.13, i32 0, i32 1
  store i32 %10, ptr %15, !tbaa !35
  %16 = getelementptr %struct.__closure_env_2, ptr %closure.env.13, i32 0, i32 2
  store %struct.IntArray %5, ptr %16, !tbaa !36
  %17 = getelementptr %struct.__closure_env_2, ptr %closure.env.13, i32 0, i32 3
  store %struct.IntArray %7, ptr %17, !tbaa !37
  %18 = getelementptr %struct.__closure_env_2, ptr %closure.env.13, i32 0, i32 4
  store %struct.IntArray %9, ptr %18, !tbaa !38
  %19 = insertvalue { ptr, ptr } undef, ptr @matmuloptnested_mat_mul_k_93, 0
  %20 = insertvalue { ptr, ptr } %19, ptr %closure.env.13, 1
  %21 = icmp slt i32 %10, %3
  br i1 %21, label %tailrec.then.22, label %tailrec.else.22
tailrec.then.22:
  %23 = extractvalue { ptr, ptr } %20, 1
  call void @matmuloptnested_mat_mul_k_93(i32 0, ptr %23)
  %24 = add nsw i32 %10, 1
  br label %loop.header
tailrec.else.22:
  ret void
}

define internal i32 @matmuloptnested_trace_loop_96(i32 %0, i32 %1, ptr align 8 dereferenceable(24) %2) #0 {
entry:
  %3 = getelementptr %struct.__closure_env_5, ptr %2, i32 0, i32 0
  %4 = load i32, ptr %3, !tbaa !45
  %5 = getelementptr %struct.__closure_env_5, ptr %2, i32 0, i32 1
  %6 = load %struct.IntArray, ptr %5, !tbaa !46
  br label %loop.header
loop.header:
  %7 = phi i32 [ %0, %entry ], [ %16, %tailrec.then.12 ]
  %8 = phi i32 [ %1, %entry ], [ %17, %tailrec.then.12 ]
  %9 = insertvalue { ptr, ptr } undef, ptr @matmuloptnested_trace_loop_96, 0
  %10 = insertvalue { ptr, ptr } %9, ptr %2, 1
  %11 = icmp slt i32 %7, %4
  br i1 %11, label %tailrec.then.12, label %tailrec.else.12
tailrec.then.12:
  %13 = mul nsw i32 %7, %4
  %14 = add nsw i32 %13, %7
  %15 = call i32 @matmuloptnested__anon_147(%struct.IntArray %6, i32 %14)
  %16 = add nsw i32 %7, 1
  %17 = add nsw i32 %8, %15
  br label %loop.header
tailrec.else.12:
  ret i32 %8
}

define internal %struct.IntArray @matmuloptnested__anon_150(i32 %0) inlinehint #0 {
entry:
  %1 = call [2 x i64] @ar_int_new(i32 %0)
  %2 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %2, align 8
  store [2 x i64] %1, ptr %2, align 1
  %3 = load %struct.IntArray, ptr %2
  ret %struct.IntArray %3
}
define internal %struct.String @matmuloptnested__anon_151(i32 %0) inlinehint #0 {
entry:
  %1 = call [2 x i64] @int_to_str(i32 %0)
  %2 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %2, align 8
  store [2 x i64] %1, ptr %2, align 1
  %3 = load %struct.String, ptr %2
  ret %struct.String %3
}
define internal void @matmuloptnested__anon_152(%struct.String %0) inlinehint #0 {
entry:
  %1 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %1, align 8
  store %struct.String %0, ptr %1
  %2 = load [2 x i64], ptr %1, align 1
  call void @__free_String([2 x i64] %2)
  ret void
}
define internal void @matmuloptnested__anon_153(%struct.String %0) inlinehint #0 {
entry:
  %1 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %1, align 8
  store %struct.String %0, ptr %1
  %2 = load [2 x i64], ptr %1, align 1
  call void @println([2 x i64] %2)
  ret void
}
define internal void @matmuloptnested__anon_154(%struct.IntArray %0) inlinehint #0 {
entry:
  %1 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %1, align 8
  store %struct.IntArray %0, ptr %1
  %2 = load [2 x i64], ptr %1, align 1
  call void @__free_IntArray([2 x i64] %2)
  ret void
}
define internal %struct.String @matmuloptnested__anon_155(%struct.String %0) inlinehint #0 {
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
define internal %struct.IntArray @matmuloptnested__anon_156(%struct.IntArray %0) inlinehint #0 {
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
define internal %struct.StringArray @matmuloptnested__anon_157(%struct.StringArray %0) inlinehint #0 {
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
define internal %struct.FloatArray @matmuloptnested__anon_158(%struct.FloatArray %0) inlinehint #0 {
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
!10 = !{!"Int", !0, i64 0}
!11 = !{!"IntArray", !0, i64 0}
!12 = !{!"__closure_env_0", !10, i64 0, !11, i64 8}
!13 = !{!"__closure_env_1", !10, i64 0, !11, i64 8, !11, i64 24, !11, i64 40}
!14 = !{!"__closure_env_2", !10, i64 0, !10, i64 4, !11, i64 8, !11, i64 24, !11, i64 40}
!15 = !{!"__closure_env_3", !10, i64 0, !10, i64 4, !10, i64 8, !11, i64 16, !11, i64 32, !10, i64 48}
!16 = !{!"__closure_env_4", !10, i64 0, !11, i64 8}
!17 = !{!"__closure_env_5", !10, i64 0, !11, i64 8}
!18 = !{!3, !1, i64 0}
!19 = !{!3, !2, i64 8}
!20 = !{!5, !1, i64 0}
!21 = !{!5, !4, i64 8}
!22 = !{!7, !1, i64 0}
!23 = !{!7, !6, i64 8}
!24 = !{!9, !1, i64 0}
!25 = !{!9, !8, i64 8}
!26 = !{!12, !10, i64 0}
!27 = !{!12, !11, i64 8}
!28 = !{!16, !10, i64 0}
!29 = !{!16, !11, i64 8}
!30 = !{!13, !10, i64 0}
!31 = !{!13, !11, i64 8}
!32 = !{!13, !11, i64 24}
!33 = !{!13, !11, i64 40}
!34 = !{!14, !10, i64 0}
!35 = !{!14, !10, i64 4}
!36 = !{!14, !11, i64 8}
!37 = !{!14, !11, i64 24}
!38 = !{!14, !11, i64 40}
!39 = !{!15, !10, i64 0}
!40 = !{!15, !10, i64 4}
!41 = !{!15, !10, i64 8}
!42 = !{!15, !11, i64 16}
!43 = !{!15, !11, i64 32}
!44 = !{!15, !10, i64 48}
!45 = !{!17, !10, i64 0}
!46 = !{!17, !11, i64 8}
