; ModuleID = 'MatMulOptNested'
target triple = "arm64-apple-macosx"
target datalayout = "e-m:o-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-n32:64-S128-Fn32"

; Native type definitions
%struct.__closure_env_3 = type { i32, i32, i32, %struct.Array, %struct.Array, i32 }
%struct.Array = type { i32, ptr }
%struct.__closure_env_4 = type { i32, %struct.Array }
%struct.__closure_env_0 = type { i32, %struct.Array }
%struct.__closure_env_1 = type { i32, %struct.Array, %struct.Array, %struct.Array }
%struct.String = type { i32, i8* }
%struct.__closure_env_5 = type { i32, %struct.Array }
%struct.__closure_env_2 = type { i32, i32, %struct.Array, %struct.Array, %struct.Array }
%struct.__closure_env_6 = type { { ptr, ptr } }

; String constants
@str.0 = private constant [16 x i8] c"Trace Checksum: ", align 1

; External functions
declare void @mml_free_raw(ptr) #0
declare void @buffer_write_int(i8*, i32) #0
declare [2 x i64] @__clone_String([2 x i64]) #0
declare [2 x i64] @char_to_str(i8 signext) #0
declare void @buffer_write_byte(i8*, i32) #0
declare i32 @open_file_read([2 x i64]) #0
declare zeroext i1 @str_eq([2 x i64], [2 x i64]) #0
declare [2 x i64] @readline() #0
declare noalias i8* @rng_new(i32) #0
declare [2 x i64] @int16_to_str(i16 signext) #0
declare i32 @rng_between(i8*, i32, i32) #0
declare i32 @open_file_write([2 x i64]) #0
declare void @__free_String([2 x i64]) #0
declare [2 x i64] @cstring_to_str(i8*) #0
declare void @buffer_writeln(i8*, [2 x i64]) #0
declare noalias i8* @__clone_Buffer(i8*) #0
declare [2 x i64] @double_to_str_fixed(double, i32) #0
declare i32 @__mml_int_shift_left(i32, i32) #0
declare void @print([2 x i64]) #0
declare [2 x i64] @sizet_to_str(i64) #0
declare void @close_file(i32) #0
declare [2 x i64] @str_strip_margin([2 x i64]) #0
declare [2 x i64] @concat([2 x i64], [2 x i64]) #0
declare noalias i8* @mkBufferWithSize(i32) #0
declare noalias i8* @to_cstr([2 x i64]) #0
declare [2 x i64] @float_to_str(float) #0
declare noalias i8* @mkBufferWithFdAndSize(i32, i32) #0
declare void @println([2 x i64]) #0
declare i32 @rng_next(i8*) #0
declare [2 x i64] @unit_to_str() #0
declare noalias i8* @mkBuffer() #0
declare i32 @__mml_int_shift_right(i32, i32) #0
declare [2 x i64] @int64_to_str(i64) #0
declare i32 @double_to_int(double) #0
declare [2 x i64] @float_to_str_fixed(float, i32) #0
declare void @buffer_write_float(i8*, float) #0
declare ptr @__mml_array_allocate(i32, i64, i64) #0
declare void @__free_Buffer(i8*) #0
declare void @mml_sys_flush() #0
declare void @buffer_writeln_float(i8*, float) #0
declare i32 @float_to_int(float) #0
declare i32 @open_file_append([2 x i64]) #0
declare i32 @__mml_int_remainder(i32, i32) #0
declare [2 x i64] @double_to_str(double) #0
declare void @flush(i8*) #0
declare [2 x i64] @bool_to_str(i1 zeroext) #0
declare noalias i8* @rng_new_random() #0
declare noalias i8* @mkBufferWithFd(i32) #0
declare noalias i8* @__clone_Rng(i8*) #0
declare [2 x i64] @read_line_fd(i32) #0
declare i32 @__mml_int_divide(i32, i32) #0
declare void @buffer_writeln_int(i8*, i32) #0
declare [2 x i64] @int_to_str(i32) #0
declare i32 @str_to_int([2 x i64]) #0
declare void @__free_Rng(i8*) #0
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

define internal i1 @matmuloptnested_op.and.2(i1 %0, { ptr, ptr } %1) #0 {
entry:
  %4 = icmp ne i1 %0, 0
  br i1 %4, label %then2, label %else3
then2:
  %5 = extractvalue { ptr, ptr } %1, 0
  %6 = extractvalue { ptr, ptr } %1, 1
  %7 = call i1 %5(ptr %6)
  br label %merge4
else3:
  br label %merge4
merge4:
  %8 = phi i1 [ %7, %then2 ], [ 0, %else3 ]
  ret i1 %8
}

define internal i1 @matmuloptnested_op.or.2(i1 %0, { ptr, ptr } %1) #0 {
entry:
  %4 = icmp ne i1 %0, 0
  br i1 %4, label %then2, label %else3
then2:
  br label %merge4
else3:
  %5 = extractvalue { ptr, ptr } %1, 0
  %6 = extractvalue { ptr, ptr } %1, 1
  %7 = call i1 %5(ptr %6)
  br label %merge4
merge4:
  %8 = phi i1 [ 1, %then2 ], [ %7, %else3 ]
  ret i1 %8
}

define internal %struct.String @matmuloptnested___mk_String(i32 %0, i8* %1) #0 {
entry:
  %2 = alloca %struct.String
  %3 = getelementptr %struct.String, %struct.String* %2, i32 0, i32 0
  store i32 %0, ptr %3, !tbaa !14
  %4 = getelementptr %struct.String, %struct.String* %2, i32 0, i32 1
  store i8* %1, ptr %4, !tbaa !15
  %5 = load %struct.String, ptr %2
  ret %struct.String %5
}

define internal void @matmuloptnested_fill_matrix(%struct.Array %0, i32 %1, i32 %2) #0 {
entry:
  %3 = mul i32 %1, %1
  %4 = alloca %struct.__closure_env_0
  %5 = getelementptr %struct.__closure_env_0, ptr %4, i32 0, i32 0
  store i32 %3, ptr %5, !tbaa !16
  %6 = getelementptr %struct.__closure_env_0, ptr %4, i32 0, i32 1
  store %struct.Array %0, ptr %6, !tbaa !17
  %7 = insertvalue { ptr, ptr } undef, ptr @matmuloptnested_fill_matrix_loop_65, 0
  %8 = insertvalue { ptr, ptr } %7, ptr %4, 1
  %9 = extractvalue { ptr, ptr } %8, 1
  call void @matmuloptnested_fill_matrix_loop_65(i32 0, i32 %2, ptr %9)
  ret void
}

define internal void @matmuloptnested_mat_mul(%struct.Array %0, %struct.Array %1, %struct.Array %2, i32 %3) #0 {
entry:
  %4 = mul i32 %3, %3
  %5 = alloca %struct.__closure_env_4
  %6 = getelementptr %struct.__closure_env_4, ptr %5, i32 0, i32 0
  store i32 %4, ptr %6, !tbaa !18
  %7 = getelementptr %struct.__closure_env_4, ptr %5, i32 0, i32 1
  store %struct.Array %2, ptr %7, !tbaa !19
  %8 = insertvalue { ptr, ptr } undef, ptr @matmuloptnested_zero_matrix_loop_67, 0
  %9 = insertvalue { ptr, ptr } %8, ptr %5, 1
  %10 = alloca %struct.__closure_env_1
  %11 = getelementptr %struct.__closure_env_1, ptr %10, i32 0, i32 0
  store i32 %3, ptr %11, !tbaa !20
  %12 = getelementptr %struct.__closure_env_1, ptr %10, i32 0, i32 1
  store %struct.Array %0, ptr %12, !tbaa !21
  %13 = getelementptr %struct.__closure_env_1, ptr %10, i32 0, i32 2
  store %struct.Array %1, ptr %13, !tbaa !22
  %14 = getelementptr %struct.__closure_env_1, ptr %10, i32 0, i32 3
  store %struct.Array %2, ptr %14, !tbaa !23
  %15 = insertvalue { ptr, ptr } undef, ptr @matmuloptnested_mat_mul_i_68, 0
  %16 = insertvalue { ptr, ptr } %15, ptr %10, 1
  %17 = extractvalue { ptr, ptr } %9, 1
  call void @matmuloptnested_zero_matrix_loop_67(i32 0, ptr %17)
  %18 = extractvalue { ptr, ptr } %16, 1
  call void @matmuloptnested_mat_mul_i_68(i32 0, ptr %18)
  ret void
}

define internal i32 @matmuloptnested_trace(%struct.Array %0, i32 %1) #0 {
entry:
  %2 = alloca %struct.__closure_env_5
  %3 = getelementptr %struct.__closure_env_5, ptr %2, i32 0, i32 0
  store i32 %1, ptr %3, !tbaa !35
  %4 = getelementptr %struct.__closure_env_5, ptr %2, i32 0, i32 1
  store %struct.Array %0, ptr %4, !tbaa !36
  %5 = insertvalue { ptr, ptr } undef, ptr @matmuloptnested_trace_loop_72, 0
  %6 = insertvalue { ptr, ptr } %5, ptr %2, 1
  %7 = extractvalue { ptr, ptr } %6, 1
  %8 = call i32 @matmuloptnested_trace_loop_72(i32 0, i32 0, ptr %7)
  ret i32 %8
}

define void @matmuloptnested_main() #0 {
entry:
  %0 = mul i32 500, 500
  %1 = call %struct.Array @matmuloptnested_array_new__instance_22(i32 %0, { ptr, ptr } { ptr @matmuloptnested__anon_74, ptr null })
  %2 = mul i32 500, 500
  %3 = call %struct.Array @matmuloptnested_array_new__instance_22(i32 %2, { ptr, ptr } { ptr @matmuloptnested__anon_75, ptr null })
  %4 = mul i32 500, 500
  %5 = call %struct.Array @matmuloptnested_array_new__instance_22(i32 %4, { ptr, ptr } { ptr @matmuloptnested__anon_76, ptr null })
  call void @matmuloptnested_fill_matrix(%struct.Array %1, i32 500, i32 42)
  call void @matmuloptnested_fill_matrix(%struct.Array %3, i32 500, i32 1337)
  call void @matmuloptnested_mat_mul(%struct.Array %1, %struct.Array %3, %struct.Array %5, i32 500)
  %6 = call i32 @matmuloptnested_trace(%struct.Array %5, i32 500)
  %7 = getelementptr [16 x i8], [16 x i8]* @str.0, i64 0, i64 0
  %8 = insertvalue %struct.String undef, i32 16, 0
  %9 = insertvalue %struct.String %8, ptr %7, 1
  %10 = call %struct.String @matmuloptnested__anon_151(i32 %6)
  %11 = call %struct.String @matmuloptnested_op.plus_plus.2(%struct.String %9, %struct.String %10)
  call void @matmuloptnested__anon_152(%struct.String %10)
  call void @matmuloptnested__anon_153(%struct.String %11)
  call void @matmuloptnested__anon_152(%struct.String %11)
  call void @matmuloptnested___free_Array_AN22_007300740064006c00690062003a003a0074007900700065006400650066003a003a0049006e007400330032(%struct.Array %5)
  call void @matmuloptnested___free_Array_AN22_007300740064006c00690062003a003a0074007900700065006400650066003a003a0049006e007400330032(%struct.Array %3)
  call void @matmuloptnested___free_Array_AN22_007300740064006c00690062003a003a0074007900700065006400650066003a003a0049006e007400330032(%struct.Array %1)
  ret void
}

define internal %struct.String @matmuloptnested___instance_105_op.caret.1(%struct.String %0) #0 {
entry:
  %1 = call %struct.String @matmuloptnested__anon_154(%struct.String %0)
  ret %struct.String %1
}

define internal i8* @matmuloptnested___instance_106_op.caret.1(i8* %0) #0 {
entry:
  %1 = call i8* @__clone_Buffer(i8* %0)
  ret i8* %1
}

define internal i8* @matmuloptnested___instance_107_op.caret.1(i8* %0) #0 {
entry:
  %1 = call i8* @__clone_Rng(i8* %0)
  ret i8* %1
}

define internal void @matmuloptnested_array_unsafe_set__instance_15(%struct.Array %0, i32 %1, i32 %2) #1 {
entry:
  %length = extractvalue %struct.Array %0, 0
  %source = extractvalue %struct.Array %0, 1
  %slot = getelementptr inbounds i32, ptr %source, i32 %1
  store i32 %2, ptr %slot
  ret void
}

define internal i32 @matmuloptnested_array_unsafe_get__instance_19(%struct.Array %0, i32 %1) #1 {
entry:
  %length = extractvalue %struct.Array %0, 0
  %source = extractvalue %struct.Array %0, 1
  %slot = getelementptr inbounds i32, ptr %source, i32 %1
  %old = load i32, ptr %slot
  ret i32 %old
}

define internal %struct.Array @matmuloptnested_array_new__instance_22(i32 %0, { ptr, ptr } %1) #0 {
entry:
  %2 = alloca %struct.__closure_env_6
  %3 = getelementptr %struct.__closure_env_6, ptr %2, i32 0, i32 0
  store { ptr, ptr } %1, ptr %3, !tbaa !37
  %4 = insertvalue { ptr, ptr } undef, ptr @matmuloptnested__anon_134, 0
  %5 = insertvalue { ptr, ptr } %4, ptr %2, 1
  %6 = call %struct.Array @matmuloptnested_array_init__instance_25(i32 %0, { ptr, ptr } %5)
  ret %struct.Array %6
}

define internal %struct.Array @matmuloptnested_array_init__instance_25(i32 %0, { ptr, ptr } %1) #1 {
entry:
  %data = call noalias ptr @__mml_array_allocate(i32 %0, i64 4, i64 4)
  %header = insertvalue %struct.Array undef, i32 %0, 0
  %array = insertvalue %struct.Array %header, ptr %data, 1
  %2 = extractvalue { ptr, ptr } %1, 0
  %3 = extractvalue { ptr, ptr } %1, 1
  %empty = icmp eq i32 %0, 0
  br i1 %empty, label %done, label %visit
visit:
  %i = phi i32 [ 0, %entry ], [ %next, %advance ]
  %4 = call i32 %2(i32 %i, ptr %3)
  %dst = getelementptr inbounds i32, ptr %data, i32 %i
  store i32 %4, ptr %dst
  br label %advance
advance:
  %next = add nuw nsw i32 %i, 1
  %more = icmp ult i32 %next, %0
  br i1 %more, label %visit, label %done
done:
  ret %struct.Array %array
}

define internal %struct.Array @matmuloptnested___clone_Array_AN22_007300740064006c00690062003a003a0074007900700065006400650066003a003a0049006e007400330032(%struct.Array %0) #0 {
entry:
  %length = extractvalue %struct.Array %0, 0
  %source = extractvalue %struct.Array %0, 1
  %data = call noalias ptr @__mml_array_allocate(i32 %length, i64 4, i64 4)
  %header = insertvalue %struct.Array undef, i32 %length, 0
  %array = insertvalue %struct.Array %header, ptr %data, 1
  %empty = icmp eq i32 %length, 0
  br i1 %empty, label %done, label %visit
visit:
  %i = phi i32 [ 0, %entry ], [ %next, %advance ]
  %slot = getelementptr inbounds i32, ptr %source, i32 %i
  %old = load i32, ptr %slot
  %dst = getelementptr inbounds i32, ptr %data, i32 %i
  store i32 %old, ptr %dst
  br label %advance
advance:
  %next = add nuw nsw i32 %i, 1
  %more = icmp ult i32 %next, %length
  br i1 %more, label %visit, label %done
done:
  ret %struct.Array %array
}

define internal void @matmuloptnested___free_Array_AN22_007300740064006c00690062003a003a0074007900700065006400650066003a003a0049006e007400330032(%struct.Array %0) #0 {
entry:
  %length = extractvalue %struct.Array %0, 0
  %source = extractvalue %struct.Array %0, 1
  call void @mml_free_raw(ptr %source)
  ret void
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
define internal void @matmuloptnested_fill_matrix_loop_65(i32 %0, i32 %1, ptr align 8 dereferenceable(24) %2) #0 {
entry:
  %3 = getelementptr %struct.__closure_env_0, ptr %2, i32 0, i32 0
  %4 = load i32, ptr %3, !tbaa !16
  %5 = getelementptr %struct.__closure_env_0, ptr %2, i32 0, i32 1
  %6 = load %struct.Array, ptr %5, !tbaa !17
  br label %loop.header
loop.header:
  %7 = phi i32 [ %0, %entry ], [ %18, %tailrec.then.12 ]
  %8 = phi i32 [ %1, %entry ], [ %15, %tailrec.then.12 ]
  %9 = insertvalue { ptr, ptr } undef, ptr @matmuloptnested_fill_matrix_loop_65, 0
  %10 = insertvalue { ptr, ptr } %9, ptr %2, 1
  %11 = icmp slt i32 %7, %4
  br i1 %11, label %tailrec.then.12, label %tailrec.else.12
tailrec.then.12:
  %13 = mul i32 %8, 25173
  %14 = add i32 %13, 13849
  %15 = call i32 @__mml_int_remainder(i32 %14, i32 65536)
  %16 = call i32 @__mml_int_remainder(i32 %15, i32 100)
  %17 = sub i32 %16, 50
  call void @matmuloptnested_array_unsafe_set__instance_15(%struct.Array %6, i32 %7, i32 %17)
  %18 = add i32 %7, 1
  br label %loop.header
tailrec.else.12:
  ret void
}

define internal void @matmuloptnested_zero_matrix_loop_67(i32 %0, ptr align 8 dereferenceable(24) %1) #0 {
entry:
  %2 = getelementptr %struct.__closure_env_4, ptr %1, i32 0, i32 0
  %3 = load i32, ptr %2, !tbaa !18
  %4 = getelementptr %struct.__closure_env_4, ptr %1, i32 0, i32 1
  %5 = load %struct.Array, ptr %4, !tbaa !19
  br label %loop.header
loop.header:
  %6 = phi i32 [ %0, %entry ], [ %11, %tailrec.then.10 ]
  %7 = insertvalue { ptr, ptr } undef, ptr @matmuloptnested_zero_matrix_loop_67, 0
  %8 = insertvalue { ptr, ptr } %7, ptr %1, 1
  %9 = icmp slt i32 %6, %3
  br i1 %9, label %tailrec.then.10, label %tailrec.else.10
tailrec.then.10:
  call void @matmuloptnested_array_unsafe_set__instance_15(%struct.Array %5, i32 %6, i32 0)
  %11 = add i32 %6, 1
  br label %loop.header
tailrec.else.10:
  ret void
}

define internal void @matmuloptnested_mat_mul_j_70(i32 %0, ptr align 8 dereferenceable(56) %1) #0 {
entry:
  %2 = getelementptr %struct.__closure_env_3, ptr %1, i32 0, i32 0
  %3 = load i32, ptr %2, !tbaa !29
  %4 = getelementptr %struct.__closure_env_3, ptr %1, i32 0, i32 1
  %5 = load i32, ptr %4, !tbaa !30
  %6 = getelementptr %struct.__closure_env_3, ptr %1, i32 0, i32 2
  %7 = load i32, ptr %6, !tbaa !31
  %8 = getelementptr %struct.__closure_env_3, ptr %1, i32 0, i32 3
  %9 = load %struct.Array, ptr %8, !tbaa !32
  %10 = getelementptr %struct.__closure_env_3, ptr %1, i32 0, i32 4
  %11 = load %struct.Array, ptr %10, !tbaa !33
  %12 = getelementptr %struct.__closure_env_3, ptr %1, i32 0, i32 5
  %13 = load i32, ptr %12, !tbaa !34
  br label %loop.header
loop.header:
  %14 = phi i32 [ %0, %entry ], [ %27, %tailrec.then.18 ]
  %15 = insertvalue { ptr, ptr } undef, ptr @matmuloptnested_mat_mul_j_70, 0
  %16 = insertvalue { ptr, ptr } %15, ptr %1, 1
  %17 = icmp slt i32 %14, %3
  br i1 %17, label %tailrec.then.18, label %tailrec.else.18
tailrec.then.18:
  %19 = mul i32 %5, %3
  %20 = add i32 %19, %14
  %21 = mul i32 %7, %3
  %22 = add i32 %21, %14
  %23 = call i32 @matmuloptnested_array_unsafe_get__instance_19(%struct.Array %9, i32 %22)
  %24 = call i32 @matmuloptnested_array_unsafe_get__instance_19(%struct.Array %11, i32 %20)
  %25 = mul i32 %13, %23
  %26 = add i32 %24, %25
  call void @matmuloptnested_array_unsafe_set__instance_15(%struct.Array %11, i32 %20, i32 %26)
  %27 = add i32 %14, 1
  br label %loop.header
tailrec.else.18:
  ret void
}

define internal void @matmuloptnested_mat_mul_k_69(i32 %0, ptr align 8 dereferenceable(56) %1) #0 {
entry:
  %closure.env.20 = alloca %struct.__closure_env_3
  %2 = getelementptr %struct.__closure_env_2, ptr %1, i32 0, i32 0
  %3 = load i32, ptr %2, !tbaa !24
  %4 = getelementptr %struct.__closure_env_2, ptr %1, i32 0, i32 1
  %5 = load i32, ptr %4, !tbaa !25
  %6 = getelementptr %struct.__closure_env_2, ptr %1, i32 0, i32 2
  %7 = load %struct.Array, ptr %6, !tbaa !26
  %8 = getelementptr %struct.__closure_env_2, ptr %1, i32 0, i32 3
  %9 = load %struct.Array, ptr %8, !tbaa !27
  %10 = getelementptr %struct.__closure_env_2, ptr %1, i32 0, i32 4
  %11 = load %struct.Array, ptr %10, !tbaa !28
  br label %loop.header
loop.header:
  %12 = phi i32 [ %0, %entry ], [ %30, %tailrec.then.16 ]
  %13 = insertvalue { ptr, ptr } undef, ptr @matmuloptnested_mat_mul_k_69, 0
  %14 = insertvalue { ptr, ptr } %13, ptr %1, 1
  %15 = icmp slt i32 %12, %3
  br i1 %15, label %tailrec.then.16, label %tailrec.else.16
tailrec.then.16:
  %17 = mul i32 %5, %3
  %18 = add i32 %17, %12
  %19 = call i32 @matmuloptnested_array_unsafe_get__instance_19(%struct.Array %7, i32 %18)
  %21 = getelementptr %struct.__closure_env_3, ptr %closure.env.20, i32 0, i32 0
  store i32 %3, ptr %21, !tbaa !29
  %22 = getelementptr %struct.__closure_env_3, ptr %closure.env.20, i32 0, i32 1
  store i32 %5, ptr %22, !tbaa !30
  %23 = getelementptr %struct.__closure_env_3, ptr %closure.env.20, i32 0, i32 2
  store i32 %12, ptr %23, !tbaa !31
  %24 = getelementptr %struct.__closure_env_3, ptr %closure.env.20, i32 0, i32 3
  store %struct.Array %9, ptr %24, !tbaa !32
  %25 = getelementptr %struct.__closure_env_3, ptr %closure.env.20, i32 0, i32 4
  store %struct.Array %11, ptr %25, !tbaa !33
  %26 = getelementptr %struct.__closure_env_3, ptr %closure.env.20, i32 0, i32 5
  store i32 %19, ptr %26, !tbaa !34
  %27 = insertvalue { ptr, ptr } undef, ptr @matmuloptnested_mat_mul_j_70, 0
  %28 = insertvalue { ptr, ptr } %27, ptr %closure.env.20, 1
  %29 = extractvalue { ptr, ptr } %28, 1
  call void @matmuloptnested_mat_mul_j_70(i32 0, ptr %29)
  %30 = add i32 %12, 1
  br label %loop.header
tailrec.else.16:
  ret void
}

define internal void @matmuloptnested_mat_mul_i_68(i32 %0, ptr align 8 dereferenceable(56) %1) #0 {
entry:
  %closure.env.13 = alloca %struct.__closure_env_2
  %2 = getelementptr %struct.__closure_env_1, ptr %1, i32 0, i32 0
  %3 = load i32, ptr %2, !tbaa !20
  %4 = getelementptr %struct.__closure_env_1, ptr %1, i32 0, i32 1
  %5 = load %struct.Array, ptr %4, !tbaa !21
  %6 = getelementptr %struct.__closure_env_1, ptr %1, i32 0, i32 2
  %7 = load %struct.Array, ptr %6, !tbaa !22
  %8 = getelementptr %struct.__closure_env_1, ptr %1, i32 0, i32 3
  %9 = load %struct.Array, ptr %8, !tbaa !23
  br label %loop.header
loop.header:
  %10 = phi i32 [ %0, %entry ], [ %24, %tailrec.then.22 ]
  %11 = insertvalue { ptr, ptr } undef, ptr @matmuloptnested_mat_mul_i_68, 0
  %12 = insertvalue { ptr, ptr } %11, ptr %1, 1
  %14 = getelementptr %struct.__closure_env_2, ptr %closure.env.13, i32 0, i32 0
  store i32 %3, ptr %14, !tbaa !24
  %15 = getelementptr %struct.__closure_env_2, ptr %closure.env.13, i32 0, i32 1
  store i32 %10, ptr %15, !tbaa !25
  %16 = getelementptr %struct.__closure_env_2, ptr %closure.env.13, i32 0, i32 2
  store %struct.Array %5, ptr %16, !tbaa !26
  %17 = getelementptr %struct.__closure_env_2, ptr %closure.env.13, i32 0, i32 3
  store %struct.Array %7, ptr %17, !tbaa !27
  %18 = getelementptr %struct.__closure_env_2, ptr %closure.env.13, i32 0, i32 4
  store %struct.Array %9, ptr %18, !tbaa !28
  %19 = insertvalue { ptr, ptr } undef, ptr @matmuloptnested_mat_mul_k_69, 0
  %20 = insertvalue { ptr, ptr } %19, ptr %closure.env.13, 1
  %21 = icmp slt i32 %10, %3
  br i1 %21, label %tailrec.then.22, label %tailrec.else.22
tailrec.then.22:
  %23 = extractvalue { ptr, ptr } %20, 1
  call void @matmuloptnested_mat_mul_k_69(i32 0, ptr %23)
  %24 = add i32 %10, 1
  br label %loop.header
tailrec.else.22:
  ret void
}

define internal i32 @matmuloptnested_trace_loop_72(i32 %0, i32 %1, ptr align 8 dereferenceable(24) %2) #0 {
entry:
  %3 = getelementptr %struct.__closure_env_5, ptr %2, i32 0, i32 0
  %4 = load i32, ptr %3, !tbaa !35
  %5 = getelementptr %struct.__closure_env_5, ptr %2, i32 0, i32 1
  %6 = load %struct.Array, ptr %5, !tbaa !36
  br label %loop.header
loop.header:
  %7 = phi i32 [ %0, %entry ], [ %16, %tailrec.then.12 ]
  %8 = phi i32 [ %1, %entry ], [ %17, %tailrec.then.12 ]
  %9 = insertvalue { ptr, ptr } undef, ptr @matmuloptnested_trace_loop_72, 0
  %10 = insertvalue { ptr, ptr } %9, ptr %2, 1
  %11 = icmp slt i32 %7, %4
  br i1 %11, label %tailrec.then.12, label %tailrec.else.12
tailrec.then.12:
  %13 = mul i32 %7, %4
  %14 = add i32 %13, %7
  %15 = call i32 @matmuloptnested_array_unsafe_get__instance_19(%struct.Array %6, i32 %14)
  %16 = add i32 %7, 1
  %17 = add i32 %8, %15
  br label %loop.header
tailrec.else.12:
  ret i32 %8
}

define internal i32 @matmuloptnested__anon_74(ptr %0) #0 {
entry:
  ret i32 0
}
define internal i32 @matmuloptnested__anon_75(ptr %0) #0 {
entry:
  ret i32 0
}
define internal i32 @matmuloptnested__anon_76(ptr %0) #0 {
entry:
  ret i32 0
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
define internal %struct.String @matmuloptnested__anon_154(%struct.String %0) inlinehint #0 {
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
define internal i32 @matmuloptnested__anon_134(i32 %0, ptr align 8 dereferenceable(16) %1) #0 {
entry:
  %2 = getelementptr %struct.__closure_env_6, ptr %1, i32 0, i32 0
  %3 = load { ptr, ptr }, ptr %2, !tbaa !37
  %4 = extractvalue { ptr, ptr } %3, 0
  %5 = extractvalue { ptr, ptr } %3, 1
  %6 = call i32 %4(ptr %5)
  ret i32 %6
}

attributes #0 = { "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #1 = { inlinehint "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }

; TBAA Metadata
!0 = !{!"MML TBAA Root"}
!1 = !{!"Int32", !0, i64 0}
!2 = !{!"CharPtr", !0, i64 0}
!3 = !{!"String", !1, i64 0, !2, i64 8}
!4 = !{!"Int", !0, i64 0}
!5 = !{!"Array", !0, i64 0}
!6 = !{!"__closure_env_0", !4, i64 0, !5, i64 8}
!7 = !{!"__closure_env_1", !4, i64 0, !5, i64 8, !5, i64 24, !5, i64 40}
!8 = !{!"__closure_env_2", !4, i64 0, !4, i64 4, !5, i64 8, !5, i64 24, !5, i64 40}
!9 = !{!"__closure_env_3", !4, i64 0, !4, i64 4, !4, i64 8, !5, i64 16, !5, i64 32, !1, i64 48}
!10 = !{!"__closure_env_4", !4, i64 0, !5, i64 8}
!11 = !{!"__closure_env_5", !4, i64 0, !5, i64 8}
!12 = !{!"Function", !0, i64 0}
!13 = !{!"__closure_env_6", !12, i64 0}
!14 = !{!3, !1, i64 0}
!15 = !{!3, !2, i64 8}
!16 = !{!6, !4, i64 0}
!17 = !{!6, !5, i64 8}
!18 = !{!10, !4, i64 0}
!19 = !{!10, !5, i64 8}
!20 = !{!7, !4, i64 0}
!21 = !{!7, !5, i64 8}
!22 = !{!7, !5, i64 24}
!23 = !{!7, !5, i64 40}
!24 = !{!8, !4, i64 0}
!25 = !{!8, !4, i64 4}
!26 = !{!8, !5, i64 8}
!27 = !{!8, !5, i64 24}
!28 = !{!8, !5, i64 40}
!29 = !{!9, !4, i64 0}
!30 = !{!9, !4, i64 4}
!31 = !{!9, !4, i64 8}
!32 = !{!9, !5, i64 16}
!33 = !{!9, !5, i64 32}
!34 = !{!9, !1, i64 48}
!35 = !{!11, !4, i64 0}
!36 = !{!11, !5, i64 8}
!37 = !{!13, !12, i64 0}
