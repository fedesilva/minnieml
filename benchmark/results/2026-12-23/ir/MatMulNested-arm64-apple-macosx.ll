; ModuleID = 'MatMulNested'
target triple = "arm64-apple-macosx"
target datalayout = "e-m:o-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-n32:64-S128-Fn32"

; Native type definitions
%struct.__closure_env_3 = type { i32, i32, i32, %struct.IntArray, %struct.IntArray }
%struct.__closure_env_4 = type { i32, %struct.IntArray }
%struct.__closure_env_1 = type { i32, %struct.IntArray, %struct.IntArray, %struct.IntArray }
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

define internal void @matmulnested_op.write.2(i8* %0, %struct.String %1) #0 {
entry:
  call void @matmulnested__anon_138(i8* %0, %struct.String %1)
  ret void
}

define internal void @matmulnested_op.writeln.2(i8* %0, %struct.String %1) #0 {
entry:
  call void @matmulnested__anon_139(i8* %0, %struct.String %1)
  ret void
}

define internal void @matmulnested_op.write_byte.2(i8* %0, i32 %1) #0 {
entry:
  call void @buffer_write_byte(i8* %0, i32 %1)
  ret void
}

define internal void @matmulnested_op.write_int.2(i8* %0, i32 %1) #0 {
entry:
  call void @buffer_write_int(i8* %0, i32 %1)
  ret void
}

define internal void @matmulnested_op.writeln_int.2(i8* %0, i32 %1) #0 {
entry:
  call void @buffer_writeln_int(i8* %0, i32 %1)
  ret void
}

define internal void @matmulnested_op.write_float.2(i8* %0, float %1) #0 {
entry:
  call void @buffer_write_float(i8* %0, float %1)
  ret void
}

define internal void @matmulnested_op.writeln_float.2(i8* %0, float %1) #0 {
entry:
  call void @buffer_writeln_float(i8* %0, float %1)
  ret void
}

define internal %struct.String @matmulnested_op.plus_plus.2(%struct.String %0, %struct.String %1) #0 {
entry:
  %2 = call %struct.String @matmulnested__anon_140(%struct.String %0, %struct.String %1)
  ret %struct.String %2
}

define internal %struct.String @matmulnested___mk_String(i32 %0, i8* %1) #0 {
entry:
  %2 = alloca %struct.String
  %3 = getelementptr %struct.String, %struct.String* %2, i32 0, i32 0
  store i32 %0, ptr %3, !tbaa !17
  %4 = getelementptr %struct.String, %struct.String* %2, i32 0, i32 1
  store i8* %1, ptr %4, !tbaa !18
  %5 = load %struct.String, ptr %2
  ret %struct.String %5
}

define internal %struct.IntArray @matmulnested___mk_IntArray(i32 %0, i32* %1) #0 {
entry:
  %2 = alloca %struct.IntArray
  %3 = getelementptr %struct.IntArray, %struct.IntArray* %2, i32 0, i32 0
  store i32 %0, ptr %3, !tbaa !19
  %4 = getelementptr %struct.IntArray, %struct.IntArray* %2, i32 0, i32 1
  store i32* %1, ptr %4, !tbaa !20
  %5 = load %struct.IntArray, ptr %2
  ret %struct.IntArray %5
}

define internal %struct.StringArray @matmulnested___mk_StringArray(i32 %0, %struct.String* %1) #0 {
entry:
  %2 = alloca %struct.StringArray
  %3 = getelementptr %struct.StringArray, %struct.StringArray* %2, i32 0, i32 0
  store i32 %0, ptr %3, !tbaa !21
  %4 = getelementptr %struct.StringArray, %struct.StringArray* %2, i32 0, i32 1
  store %struct.String* %1, ptr %4, !tbaa !22
  %5 = load %struct.StringArray, ptr %2
  ret %struct.StringArray %5
}

define internal %struct.FloatArray @matmulnested___mk_FloatArray(i32 %0, float* %1) #0 {
entry:
  %2 = alloca %struct.FloatArray
  %3 = getelementptr %struct.FloatArray, %struct.FloatArray* %2, i32 0, i32 0
  store i32 %0, ptr %3, !tbaa !23
  %4 = getelementptr %struct.FloatArray, %struct.FloatArray* %2, i32 0, i32 1
  store float* %1, ptr %4, !tbaa !24
  %5 = load %struct.FloatArray, ptr %2
  ret %struct.FloatArray %5
}

define internal void @matmulnested_fill_matrix(%struct.IntArray %0, i32 %1, i32 %2) #0 {
entry:
  %3 = mul nsw i32 %1, %1
  %4 = alloca %struct.__closure_env_0
  %5 = getelementptr %struct.__closure_env_0, ptr %4, i32 0, i32 0
  store i32 %3, ptr %5, !tbaa !25
  %6 = getelementptr %struct.__closure_env_0, ptr %4, i32 0, i32 1
  store %struct.IntArray %0, ptr %6, !tbaa !26
  %7 = insertvalue { ptr, ptr } undef, ptr @matmulnested_fill_matrix_loop_89, 0
  %8 = insertvalue { ptr, ptr } %7, ptr %4, 1
  %9 = extractvalue { ptr, ptr } %8, 1
  call void @matmulnested_fill_matrix_loop_89(i32 0, i32 %2, ptr %9)
  ret void
}

define internal void @matmulnested_mat_mul(%struct.IntArray %0, %struct.IntArray %1, %struct.IntArray %2, i32 %3) #0 {
entry:
  %4 = alloca %struct.__closure_env_1
  %5 = getelementptr %struct.__closure_env_1, ptr %4, i32 0, i32 0
  store i32 %3, ptr %5, !tbaa !27
  %6 = getelementptr %struct.__closure_env_1, ptr %4, i32 0, i32 1
  store %struct.IntArray %2, ptr %6, !tbaa !28
  %7 = getelementptr %struct.__closure_env_1, ptr %4, i32 0, i32 2
  store %struct.IntArray %0, ptr %7, !tbaa !29
  %8 = getelementptr %struct.__closure_env_1, ptr %4, i32 0, i32 3
  store %struct.IntArray %1, ptr %8, !tbaa !30
  %9 = insertvalue { ptr, ptr } undef, ptr @matmulnested_mat_mul_i_91, 0
  %10 = insertvalue { ptr, ptr } %9, ptr %4, 1
  %11 = extractvalue { ptr, ptr } %10, 1
  call void @matmulnested_mat_mul_i_91(i32 0, ptr %11)
  ret void
}

define internal i32 @matmulnested_trace(%struct.IntArray %0, i32 %1) #0 {
entry:
  %2 = alloca %struct.__closure_env_4
  %3 = getelementptr %struct.__closure_env_4, ptr %2, i32 0, i32 0
  store i32 %1, ptr %3, !tbaa !41
  %4 = getelementptr %struct.__closure_env_4, ptr %2, i32 0, i32 1
  store %struct.IntArray %0, ptr %4, !tbaa !42
  %5 = insertvalue { ptr, ptr } undef, ptr @matmulnested_trace_loop_95, 0
  %6 = insertvalue { ptr, ptr } %5, ptr %2, 1
  %7 = extractvalue { ptr, ptr } %6, 1
  %8 = call i32 @matmulnested_trace_loop_95(i32 0, i32 0, ptr %7)
  ret i32 %8
}

define void @matmulnested_main() #0 {
entry:
  %0 = mul nsw i32 500, 500
  %1 = call %struct.IntArray @matmulnested__anon_148(i32 %0)
  %2 = mul nsw i32 500, 500
  %3 = call %struct.IntArray @matmulnested__anon_148(i32 %2)
  %4 = mul nsw i32 500, 500
  %5 = call %struct.IntArray @matmulnested__anon_148(i32 %4)
  call void @matmulnested_fill_matrix(%struct.IntArray %1, i32 500, i32 42)
  call void @matmulnested_fill_matrix(%struct.IntArray %3, i32 500, i32 1337)
  call void @matmulnested_mat_mul(%struct.IntArray %1, %struct.IntArray %3, %struct.IntArray %5, i32 500)
  %6 = call i32 @matmulnested_trace(%struct.IntArray %5, i32 500)
  %7 = getelementptr [16 x i8], [16 x i8]* @str.0, i64 0, i64 0
  %8 = insertvalue %struct.String undef, i32 16, 0
  %9 = insertvalue %struct.String %8, ptr %7, 1
  %10 = call %struct.String @matmulnested__anon_149(i32 %6)
  %11 = call %struct.String @matmulnested_op.plus_plus.2(%struct.String %9, %struct.String %10)
  call void @matmulnested__anon_150(%struct.String %10)
  call void @matmulnested__anon_151(%struct.String %11)
  call void @matmulnested__anon_150(%struct.String %11)
  call void @matmulnested__anon_152(%struct.IntArray %5)
  call void @matmulnested__anon_152(%struct.IntArray %3)
  call void @matmulnested__anon_152(%struct.IntArray %1)
  ret void
}

define internal %struct.String @matmulnested___instance_121_op.caret.1(%struct.String %0) #0 {
entry:
  %1 = call %struct.String @matmulnested__anon_153(%struct.String %0)
  ret %struct.String %1
}

define internal i8* @matmulnested___instance_122_op.caret.1(i8* %0) #0 {
entry:
  %1 = call i8* @__clone_Buffer(i8* %0)
  ret i8* %1
}

define internal i8* @matmulnested___instance_123_op.caret.1(i8* %0) #0 {
entry:
  %1 = call i8* @__clone_Rng(i8* %0)
  ret i8* %1
}

define internal %struct.IntArray @matmulnested___instance_124_op.caret.1(%struct.IntArray %0) #0 {
entry:
  %1 = call %struct.IntArray @matmulnested__anon_154(%struct.IntArray %0)
  ret %struct.IntArray %1
}

define internal %struct.StringArray @matmulnested___instance_125_op.caret.1(%struct.StringArray %0) #0 {
entry:
  %1 = call %struct.StringArray @matmulnested__anon_155(%struct.StringArray %0)
  ret %struct.StringArray %1
}

define internal %struct.FloatArray @matmulnested___instance_126_op.caret.1(%struct.FloatArray %0) #0 {
entry:
  %1 = call %struct.FloatArray @matmulnested__anon_156(%struct.FloatArray %0)
  ret %struct.FloatArray %1
}

define internal void @matmulnested___free_closure(ptr %0) #0 {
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
  call void @matmulnested_main()
  call void @mml_sys_flush()
  ret i32 0
}

define internal void @matmulnested__anon_138(i8* %0, %struct.String %1) inlinehint #0 {
entry:
  %2 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %2, align 8
  store %struct.String %1, ptr %2
  %3 = load [2 x i64], ptr %2, align 1
  call void @buffer_write(i8* %0, [2 x i64] %3)
  ret void
}
define internal void @matmulnested__anon_139(i8* %0, %struct.String %1) inlinehint #0 {
entry:
  %2 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %2, align 8
  store %struct.String %1, ptr %2
  %3 = load [2 x i64], ptr %2, align 1
  call void @buffer_writeln(i8* %0, [2 x i64] %3)
  ret void
}
define internal %struct.String @matmulnested__anon_140(%struct.String %0, %struct.String %1) inlinehint #0 {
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
define internal void @matmulnested__anon_142(%struct.IntArray %0, i32 %1, i32 %2) inlinehint #0 {
entry:
  %3 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %3, align 8
  store %struct.IntArray %0, ptr %3
  %4 = load [2 x i64], ptr %3, align 1
  call void @unsafe_ar_int_set([2 x i64] %4, i32 %1, i32 %2)
  ret void
}
define internal void @matmulnested_fill_matrix_loop_89(i32 %0, i32 %1, ptr align 8 dereferenceable(24) %2) #0 {
entry:
  %3 = getelementptr %struct.__closure_env_0, ptr %2, i32 0, i32 0
  %4 = load i32, ptr %3, !tbaa !25
  %5 = getelementptr %struct.__closure_env_0, ptr %2, i32 0, i32 1
  %6 = load %struct.IntArray, ptr %5, !tbaa !26
  br label %loop.header
loop.header:
  %7 = phi i32 [ %0, %entry ], [ %18, %tailrec.then.12 ]
  %8 = phi i32 [ %1, %entry ], [ %15, %tailrec.then.12 ]
  %9 = insertvalue { ptr, ptr } undef, ptr @matmulnested_fill_matrix_loop_89, 0
  %10 = insertvalue { ptr, ptr } %9, ptr %2, 1
  %11 = icmp slt i32 %7, %4
  br i1 %11, label %tailrec.then.12, label %tailrec.else.12
tailrec.then.12:
  %13 = mul nsw i32 %8, 25173
  %14 = add nsw i32 %13, 13849
  %15 = srem i32 %14, 65536
  %16 = srem i32 %15, 100
  %17 = sub i32 %16, 50
  call void @matmulnested__anon_142(%struct.IntArray %6, i32 %7, i32 %17)
  %18 = add nsw i32 %7, 1
  br label %loop.header
tailrec.else.12:
  ret void
}

define internal i32 @matmulnested__anon_146(%struct.IntArray %0, i32 %1) inlinehint #0 {
entry:
  %2 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %2, align 8
  store %struct.IntArray %0, ptr %2
  %3 = load [2 x i64], ptr %2, align 1
  %4 = call i32 @unsafe_ar_int_get([2 x i64] %3, i32 %1)
  ret i32 %4
}
define internal i32 @matmulnested_mat_mul_k_93(i32 %0, i32 %1, ptr align 8 dereferenceable(48) %2) #0 {
entry:
  %3 = getelementptr %struct.__closure_env_3, ptr %2, i32 0, i32 0
  %4 = load i32, ptr %3, !tbaa !36
  %5 = getelementptr %struct.__closure_env_3, ptr %2, i32 0, i32 1
  %6 = load i32, ptr %5, !tbaa !37
  %7 = getelementptr %struct.__closure_env_3, ptr %2, i32 0, i32 2
  %8 = load i32, ptr %7, !tbaa !38
  %9 = getelementptr %struct.__closure_env_3, ptr %2, i32 0, i32 3
  %10 = load %struct.IntArray, ptr %9, !tbaa !39
  %11 = getelementptr %struct.__closure_env_3, ptr %2, i32 0, i32 4
  %12 = load %struct.IntArray, ptr %11, !tbaa !40
  br label %loop.header
loop.header:
  %13 = phi i32 [ %0, %entry ], [ %25, %tailrec.then.18 ]
  %14 = phi i32 [ %1, %entry ], [ %27, %tailrec.then.18 ]
  %15 = insertvalue { ptr, ptr } undef, ptr @matmulnested_mat_mul_k_93, 0
  %16 = insertvalue { ptr, ptr } %15, ptr %2, 1
  %17 = icmp slt i32 %13, %4
  br i1 %17, label %tailrec.then.18, label %tailrec.else.18
tailrec.then.18:
  %19 = mul nsw i32 %6, %4
  %20 = add nsw i32 %19, %13
  %21 = mul nsw i32 %13, %4
  %22 = add nsw i32 %21, %8
  %23 = call i32 @matmulnested__anon_146(%struct.IntArray %10, i32 %20)
  %24 = call i32 @matmulnested__anon_146(%struct.IntArray %12, i32 %22)
  %25 = add nsw i32 %13, 1
  %26 = mul nsw i32 %23, %24
  %27 = add nsw i32 %14, %26
  br label %loop.header
tailrec.else.18:
  ret i32 %14
}

define internal void @matmulnested_mat_mul_j_92(i32 %0, ptr align 8 dereferenceable(56) %1) #0 {
entry:
  %closure.env.15 = alloca %struct.__closure_env_3
  %2 = getelementptr %struct.__closure_env_2, ptr %1, i32 0, i32 0
  %3 = load i32, ptr %2, !tbaa !31
  %4 = getelementptr %struct.__closure_env_2, ptr %1, i32 0, i32 1
  %5 = load i32, ptr %4, !tbaa !32
  %6 = getelementptr %struct.__closure_env_2, ptr %1, i32 0, i32 2
  %7 = load %struct.IntArray, ptr %6, !tbaa !33
  %8 = getelementptr %struct.__closure_env_2, ptr %1, i32 0, i32 3
  %9 = load %struct.IntArray, ptr %8, !tbaa !34
  %10 = getelementptr %struct.__closure_env_2, ptr %1, i32 0, i32 4
  %11 = load %struct.IntArray, ptr %10, !tbaa !35
  br label %loop.header
loop.header:
  %12 = phi i32 [ %0, %entry ], [ %29, %tailrec.then.24 ]
  %13 = insertvalue { ptr, ptr } undef, ptr @matmulnested_mat_mul_j_92, 0
  %14 = insertvalue { ptr, ptr } %13, ptr %1, 1
  %16 = getelementptr %struct.__closure_env_3, ptr %closure.env.15, i32 0, i32 0
  store i32 %3, ptr %16, !tbaa !36
  %17 = getelementptr %struct.__closure_env_3, ptr %closure.env.15, i32 0, i32 1
  store i32 %5, ptr %17, !tbaa !37
  %18 = getelementptr %struct.__closure_env_3, ptr %closure.env.15, i32 0, i32 2
  store i32 %12, ptr %18, !tbaa !38
  %19 = getelementptr %struct.__closure_env_3, ptr %closure.env.15, i32 0, i32 3
  store %struct.IntArray %9, ptr %19, !tbaa !39
  %20 = getelementptr %struct.__closure_env_3, ptr %closure.env.15, i32 0, i32 4
  store %struct.IntArray %11, ptr %20, !tbaa !40
  %21 = insertvalue { ptr, ptr } undef, ptr @matmulnested_mat_mul_k_93, 0
  %22 = insertvalue { ptr, ptr } %21, ptr %closure.env.15, 1
  %23 = icmp slt i32 %12, %3
  br i1 %23, label %tailrec.then.24, label %tailrec.else.24
tailrec.then.24:
  %25 = extractvalue { ptr, ptr } %22, 1
  %26 = call i32 @matmulnested_mat_mul_k_93(i32 0, i32 0, ptr %25)
  %27 = mul nsw i32 %5, %3
  %28 = add nsw i32 %27, %12
  call void @matmulnested__anon_142(%struct.IntArray %7, i32 %28, i32 %26)
  %29 = add nsw i32 %12, 1
  br label %loop.header
tailrec.else.24:
  ret void
}

define internal void @matmulnested_mat_mul_i_91(i32 %0, ptr align 8 dereferenceable(56) %1) #0 {
entry:
  %closure.env.13 = alloca %struct.__closure_env_2
  %2 = getelementptr %struct.__closure_env_1, ptr %1, i32 0, i32 0
  %3 = load i32, ptr %2, !tbaa !27
  %4 = getelementptr %struct.__closure_env_1, ptr %1, i32 0, i32 1
  %5 = load %struct.IntArray, ptr %4, !tbaa !28
  %6 = getelementptr %struct.__closure_env_1, ptr %1, i32 0, i32 2
  %7 = load %struct.IntArray, ptr %6, !tbaa !29
  %8 = getelementptr %struct.__closure_env_1, ptr %1, i32 0, i32 3
  %9 = load %struct.IntArray, ptr %8, !tbaa !30
  br label %loop.header
loop.header:
  %10 = phi i32 [ %0, %entry ], [ %24, %tailrec.then.22 ]
  %11 = insertvalue { ptr, ptr } undef, ptr @matmulnested_mat_mul_i_91, 0
  %12 = insertvalue { ptr, ptr } %11, ptr %1, 1
  %14 = getelementptr %struct.__closure_env_2, ptr %closure.env.13, i32 0, i32 0
  store i32 %3, ptr %14, !tbaa !31
  %15 = getelementptr %struct.__closure_env_2, ptr %closure.env.13, i32 0, i32 1
  store i32 %10, ptr %15, !tbaa !32
  %16 = getelementptr %struct.__closure_env_2, ptr %closure.env.13, i32 0, i32 2
  store %struct.IntArray %5, ptr %16, !tbaa !33
  %17 = getelementptr %struct.__closure_env_2, ptr %closure.env.13, i32 0, i32 3
  store %struct.IntArray %7, ptr %17, !tbaa !34
  %18 = getelementptr %struct.__closure_env_2, ptr %closure.env.13, i32 0, i32 4
  store %struct.IntArray %9, ptr %18, !tbaa !35
  %19 = insertvalue { ptr, ptr } undef, ptr @matmulnested_mat_mul_j_92, 0
  %20 = insertvalue { ptr, ptr } %19, ptr %closure.env.13, 1
  %21 = icmp slt i32 %10, %3
  br i1 %21, label %tailrec.then.22, label %tailrec.else.22
tailrec.then.22:
  %23 = extractvalue { ptr, ptr } %20, 1
  call void @matmulnested_mat_mul_j_92(i32 0, ptr %23)
  %24 = add nsw i32 %10, 1
  br label %loop.header
tailrec.else.22:
  ret void
}

define internal i32 @matmulnested_trace_loop_95(i32 %0, i32 %1, ptr align 8 dereferenceable(24) %2) #0 {
entry:
  %3 = getelementptr %struct.__closure_env_4, ptr %2, i32 0, i32 0
  %4 = load i32, ptr %3, !tbaa !41
  %5 = getelementptr %struct.__closure_env_4, ptr %2, i32 0, i32 1
  %6 = load %struct.IntArray, ptr %5, !tbaa !42
  br label %loop.header
loop.header:
  %7 = phi i32 [ %0, %entry ], [ %16, %tailrec.then.12 ]
  %8 = phi i32 [ %1, %entry ], [ %17, %tailrec.then.12 ]
  %9 = insertvalue { ptr, ptr } undef, ptr @matmulnested_trace_loop_95, 0
  %10 = insertvalue { ptr, ptr } %9, ptr %2, 1
  %11 = icmp slt i32 %7, %4
  br i1 %11, label %tailrec.then.12, label %tailrec.else.12
tailrec.then.12:
  %13 = mul nsw i32 %7, %4
  %14 = add nsw i32 %13, %7
  %15 = call i32 @matmulnested__anon_146(%struct.IntArray %6, i32 %14)
  %16 = add nsw i32 %7, 1
  %17 = add nsw i32 %8, %15
  br label %loop.header
tailrec.else.12:
  ret i32 %8
}

define internal %struct.IntArray @matmulnested__anon_148(i32 %0) inlinehint #0 {
entry:
  %1 = call [2 x i64] @ar_int_new(i32 %0)
  %2 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %2, align 8
  store [2 x i64] %1, ptr %2, align 1
  %3 = load %struct.IntArray, ptr %2
  ret %struct.IntArray %3
}
define internal %struct.String @matmulnested__anon_149(i32 %0) inlinehint #0 {
entry:
  %1 = call [2 x i64] @int_to_str(i32 %0)
  %2 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %2, align 8
  store [2 x i64] %1, ptr %2, align 1
  %3 = load %struct.String, ptr %2
  ret %struct.String %3
}
define internal void @matmulnested__anon_150(%struct.String %0) inlinehint #0 {
entry:
  %1 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %1, align 8
  store %struct.String %0, ptr %1
  %2 = load [2 x i64], ptr %1, align 1
  call void @__free_String([2 x i64] %2)
  ret void
}
define internal void @matmulnested__anon_151(%struct.String %0) inlinehint #0 {
entry:
  %1 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %1, align 8
  store %struct.String %0, ptr %1
  %2 = load [2 x i64], ptr %1, align 1
  call void @println([2 x i64] %2)
  ret void
}
define internal void @matmulnested__anon_152(%struct.IntArray %0) inlinehint #0 {
entry:
  %1 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %1, align 8
  store %struct.IntArray %0, ptr %1
  %2 = load [2 x i64], ptr %1, align 1
  call void @__free_IntArray([2 x i64] %2)
  ret void
}
define internal %struct.String @matmulnested__anon_153(%struct.String %0) inlinehint #0 {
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
define internal %struct.IntArray @matmulnested__anon_154(%struct.IntArray %0) inlinehint #0 {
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
define internal %struct.StringArray @matmulnested__anon_155(%struct.StringArray %0) inlinehint #0 {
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
define internal %struct.FloatArray @matmulnested__anon_156(%struct.FloatArray %0) inlinehint #0 {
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
!15 = !{!"__closure_env_3", !10, i64 0, !10, i64 4, !10, i64 8, !11, i64 16, !11, i64 32}
!16 = !{!"__closure_env_4", !10, i64 0, !11, i64 8}
!17 = !{!3, !1, i64 0}
!18 = !{!3, !2, i64 8}
!19 = !{!5, !1, i64 0}
!20 = !{!5, !4, i64 8}
!21 = !{!7, !1, i64 0}
!22 = !{!7, !6, i64 8}
!23 = !{!9, !1, i64 0}
!24 = !{!9, !8, i64 8}
!25 = !{!12, !10, i64 0}
!26 = !{!12, !11, i64 8}
!27 = !{!13, !10, i64 0}
!28 = !{!13, !11, i64 8}
!29 = !{!13, !11, i64 24}
!30 = !{!13, !11, i64 40}
!31 = !{!14, !10, i64 0}
!32 = !{!14, !10, i64 4}
!33 = !{!14, !11, i64 8}
!34 = !{!14, !11, i64 24}
!35 = !{!14, !11, i64 40}
!36 = !{!15, !10, i64 0}
!37 = !{!15, !10, i64 4}
!38 = !{!15, !10, i64 8}
!39 = !{!15, !11, i64 16}
!40 = !{!15, !11, i64 32}
!41 = !{!16, !10, i64 0}
!42 = !{!16, !11, i64 8}
