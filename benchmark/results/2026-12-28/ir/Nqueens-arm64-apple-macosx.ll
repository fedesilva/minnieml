; ModuleID = 'Nqueens'
target triple = "arm64-apple-macosx"
target datalayout = "e-m:o-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-n32:64-S128-Fn32"

; Native type definitions
%struct.Array = type { i32, ptr }
%struct.String = type { i32, i8* }
%struct.__closure_env_0 = type { { ptr, ptr } }

; String constants
@str.0 = private constant [14 x i8] c"Solutions for ", align 1
@str.1 = private constant [9 x i8] c"-queens: ", align 1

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

define internal void @nqueens_op.write.2(i8* %0, %struct.String %1) #0 {
entry:
  call void @nqueens__anon_132(i8* %0, %struct.String %1)
  ret void
}

define internal void @nqueens_op.writeln.2(i8* %0, %struct.String %1) #0 {
entry:
  call void @nqueens__anon_133(i8* %0, %struct.String %1)
  ret void
}

define internal void @nqueens_op.write_byte.2(i8* %0, i32 %1) #0 {
entry:
  call void @buffer_write_byte(i8* %0, i32 %1)
  ret void
}

define internal void @nqueens_op.write_int.2(i8* %0, i32 %1) #0 {
entry:
  call void @buffer_write_int(i8* %0, i32 %1)
  ret void
}

define internal void @nqueens_op.writeln_int.2(i8* %0, i32 %1) #0 {
entry:
  call void @buffer_writeln_int(i8* %0, i32 %1)
  ret void
}

define internal void @nqueens_op.write_float.2(i8* %0, float %1) #0 {
entry:
  call void @buffer_write_float(i8* %0, float %1)
  ret void
}

define internal void @nqueens_op.writeln_float.2(i8* %0, float %1) #0 {
entry:
  call void @buffer_writeln_float(i8* %0, float %1)
  ret void
}

define internal %struct.String @nqueens_op.plus_plus.2(%struct.String %0, %struct.String %1) #0 {
entry:
  %2 = call %struct.String @nqueens__anon_134(%struct.String %0, %struct.String %1)
  ret %struct.String %2
}

define internal i1 @nqueens_op.and.2(i1 %0, { ptr, ptr } %1) #0 {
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

define internal i1 @nqueens_op.or.2(i1 %0, { ptr, ptr } %1) #0 {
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

define internal %struct.String @nqueens___mk_String(i32 %0, i8* %1) #0 {
entry:
  %2 = alloca %struct.String
  %3 = getelementptr %struct.String, %struct.String* %2, i32 0, i32 0
  store i32 %0, ptr %3, !tbaa !6
  %4 = getelementptr %struct.String, %struct.String* %2, i32 0, i32 1
  store i8* %1, ptr %4, !tbaa !7
  %5 = load %struct.String, ptr %2
  ret %struct.String %5
}

define internal i32 @nqueens_abs(i32 %0) #0 {
entry:
  %1 = icmp slt i32 %0, 0
  br i1 %1, label %then2, label %else3
then2:
  %5 = sub i32 0, %0
  br label %merge4
else3:
  br label %merge4
merge4:
  %6 = phi i32 [ %5, %then2 ], [ %0, %else3 ]
  ret i32 %6
}

define internal i1 @nqueens_is_safe(%struct.Array %0, i32 %1, i32 %2) #0 {
entry:
  %3 = call i1 @nqueens_is_safe_loop_66(%struct.Array %0, i32 %1, i32 %2, i32 0)
  ret i1 %3
}

define internal i32 @nqueens_solve_cols(%struct.Array %0, i32 %1, i32 %2, i32 %3, i32 %4) #0 {
entry:
  br label %loop.header
loop.header:
  %5 = phi %struct.Array [ %0, %entry ], [ %5, %merge15 ]
  %6 = phi i32 [ %1, %entry ], [ %6, %merge15 ]
  %7 = phi i32 [ %2, %entry ], [ %7, %merge15 ]
  %8 = phi i32 [ %3, %entry ], [ %26, %merge15 ]
  %9 = phi i32 [ %4, %entry ], [ %25, %merge15 ]
  %10 = icmp sge i32 %8, %7
  br i1 %10, label %tailrec.then.11, label %tailrec.else.11
tailrec.then.11:
  ret i32 %9
tailrec.else.11:
  %12 = call i1 @nqueens_is_safe(%struct.Array %5, i32 %6, i32 %8)
  br i1 %12, label %then13, label %else14
then13:
  call void @nqueens_array_unsafe_set__instance_18(%struct.Array %5, i32 %6, i32 %8)
  %16 = sub i32 %7, 1
  %17 = icmp eq i32 %6, %16
  br i1 %17, label %then18, label %else19
then18:
  br label %merge20
else19:
  %21 = add i32 %6, 1
  %22 = call i32 @nqueens_solve_cols(%struct.Array %5, i32 %21, i32 %7, i32 0, i32 0)
  br label %merge20
merge20:
  %23 = phi i32 [ 1, %then18 ], [ %22, %else19 ]
  br label %merge15
else14:
  br label %merge15
merge15:
  %24 = phi i32 [ %23, %merge20 ], [ 0, %else14 ]
  %25 = add i32 %9, %24
  %26 = add i32 %8, 1
  br label %loop.header
}

define void @nqueens_main() #0 {
entry:
  %0 = call %struct.Array @nqueens_array_new__instance_22(i32 12, { ptr, ptr } { ptr @nqueens__anon_69, ptr null })
  %1 = call i32 @nqueens_solve_cols(%struct.Array %0, i32 0, i32 12, i32 0, i32 0)
  %2 = getelementptr [14 x i8], [14 x i8]* @str.0, i64 0, i64 0
  %3 = insertvalue %struct.String undef, i32 14, 0
  %4 = insertvalue %struct.String %3, ptr %2, 1
  %5 = call %struct.String @nqueens__anon_137(i32 12)
  %6 = getelementptr [9 x i8], [9 x i8]* @str.1, i64 0, i64 0
  %7 = insertvalue %struct.String undef, i32 9, 0
  %8 = insertvalue %struct.String %7, ptr %6, 1
  %9 = call %struct.String @nqueens__anon_137(i32 %1)
  %10 = call %struct.String @nqueens_op.plus_plus.2(%struct.String %8, %struct.String %9)
  call void @nqueens__anon_138(%struct.String %9)
  %11 = call %struct.String @nqueens_op.plus_plus.2(%struct.String %5, %struct.String %10)
  call void @nqueens__anon_138(%struct.String %10)
  call void @nqueens__anon_138(%struct.String %5)
  %12 = call %struct.String @nqueens_op.plus_plus.2(%struct.String %4, %struct.String %11)
  call void @nqueens__anon_138(%struct.String %11)
  call void @nqueens__anon_139(%struct.String %12)
  call void @nqueens__anon_138(%struct.String %12)
  call void @nqueens___free_Array_AN22_007300740064006c00690062003a003a0074007900700065006400650066003a003a0049006e007400330032(%struct.Array %0)
  ret void
}

define internal %struct.String @nqueens___instance_105_op.caret.1(%struct.String %0) #0 {
entry:
  %1 = call %struct.String @nqueens__anon_140(%struct.String %0)
  ret %struct.String %1
}

define internal i8* @nqueens___instance_106_op.caret.1(i8* %0) #0 {
entry:
  %1 = call i8* @__clone_Buffer(i8* %0)
  ret i8* %1
}

define internal i8* @nqueens___instance_107_op.caret.1(i8* %0) #0 {
entry:
  %1 = call i8* @__clone_Rng(i8* %0)
  ret i8* %1
}

define internal i32 @nqueens_array_unsafe_get__instance_15(%struct.Array %0, i32 %1) #1 {
entry:
  %length = extractvalue %struct.Array %0, 0
  %source = extractvalue %struct.Array %0, 1
  %slot = getelementptr inbounds i32, ptr %source, i32 %1
  %old = load i32, ptr %slot
  ret i32 %old
}

define internal void @nqueens_array_unsafe_set__instance_18(%struct.Array %0, i32 %1, i32 %2) #1 {
entry:
  %length = extractvalue %struct.Array %0, 0
  %source = extractvalue %struct.Array %0, 1
  %slot = getelementptr inbounds i32, ptr %source, i32 %1
  store i32 %2, ptr %slot
  ret void
}

define internal %struct.Array @nqueens_array_new__instance_22(i32 %0, { ptr, ptr } %1) #0 {
entry:
  %2 = alloca %struct.__closure_env_0
  %3 = getelementptr %struct.__closure_env_0, ptr %2, i32 0, i32 0
  store { ptr, ptr } %1, ptr %3, !tbaa !8
  %4 = insertvalue { ptr, ptr } undef, ptr @nqueens__anon_127, 0
  %5 = insertvalue { ptr, ptr } %4, ptr %2, 1
  %6 = call %struct.Array @nqueens_array_init__instance_25(i32 %0, { ptr, ptr } %5)
  ret %struct.Array %6
}

define internal %struct.Array @nqueens_array_init__instance_25(i32 %0, { ptr, ptr } %1) #1 {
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

define internal %struct.Array @nqueens___clone_Array_AN22_007300740064006c00690062003a003a0074007900700065006400650066003a003a0049006e007400330032(%struct.Array %0) #0 {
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

define internal void @nqueens___free_Array_AN22_007300740064006c00690062003a003a0074007900700065006400650066003a003a0049006e007400330032(%struct.Array %0) #0 {
entry:
  %length = extractvalue %struct.Array %0, 0
  %source = extractvalue %struct.Array %0, 1
  call void @mml_free_raw(ptr %source)
  ret void
}

define internal void @nqueens___free_closure(ptr %0) #0 {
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
  call void @nqueens_main()
  call void @mml_sys_flush()
  ret i32 0
}

define internal void @nqueens__anon_132(i8* %0, %struct.String %1) inlinehint #0 {
entry:
  %2 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %2, align 8
  store %struct.String %1, ptr %2
  %3 = load [2 x i64], ptr %2, align 1
  call void @buffer_write(i8* %0, [2 x i64] %3)
  ret void
}
define internal void @nqueens__anon_133(i8* %0, %struct.String %1) inlinehint #0 {
entry:
  %2 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %2, align 8
  store %struct.String %1, ptr %2
  %3 = load [2 x i64], ptr %2, align 1
  call void @buffer_writeln(i8* %0, [2 x i64] %3)
  ret void
}
define internal %struct.String @nqueens__anon_134(%struct.String %0, %struct.String %1) inlinehint #0 {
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
define internal i1 @nqueens_is_safe_loop_66(%struct.Array %0, i32 %1, i32 %2, i32 %3) #0 {
entry:
  br label %loop.header
loop.header:
  %4 = phi %struct.Array [ %0, %entry ], [ %4, %tailrec.else.18 ]
  %5 = phi i32 [ %1, %entry ], [ %5, %tailrec.else.18 ]
  %6 = phi i32 [ %2, %entry ], [ %6, %tailrec.else.18 ]
  %7 = phi i32 [ %3, %entry ], [ %19, %tailrec.else.18 ]
  %8 = icmp sge i32 %7, %5
  br i1 %8, label %tailrec.then.9, label %tailrec.else.9
tailrec.then.9:
  ret i1 1
tailrec.else.9:
  %10 = call i32 @nqueens_array_unsafe_get__instance_15(%struct.Array %4, i32 %7)
  %11 = icmp eq i32 %10, %6
  %12 = sub i32 %5, %7
  %13 = call i32 @nqueens_abs(i32 %12)
  %14 = sub i32 %6, %10
  %15 = call i32 @nqueens_abs(i32 %14)
  %16 = icmp eq i32 %13, %15
  br i1 %11, label %tailrec.then.17, label %tailrec.else.17
tailrec.then.17:
  ret i1 0
tailrec.else.17:
  br i1 %16, label %tailrec.then.18, label %tailrec.else.18
tailrec.then.18:
  ret i1 0
tailrec.else.18:
  %19 = add i32 %7, 1
  br label %loop.header
}

define internal i32 @nqueens__anon_69(ptr %0) #0 {
entry:
  ret i32 0
}
define internal %struct.String @nqueens__anon_137(i32 %0) inlinehint #0 {
entry:
  %1 = call [2 x i64] @int_to_str(i32 %0)
  %2 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %2, align 8
  store [2 x i64] %1, ptr %2, align 1
  %3 = load %struct.String, ptr %2
  ret %struct.String %3
}
define internal void @nqueens__anon_138(%struct.String %0) inlinehint #0 {
entry:
  %1 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %1, align 8
  store %struct.String %0, ptr %1
  %2 = load [2 x i64], ptr %1, align 1
  call void @__free_String([2 x i64] %2)
  ret void
}
define internal void @nqueens__anon_139(%struct.String %0) inlinehint #0 {
entry:
  %1 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %1, align 8
  store %struct.String %0, ptr %1
  %2 = load [2 x i64], ptr %1, align 1
  call void @println([2 x i64] %2)
  ret void
}
define internal %struct.String @nqueens__anon_140(%struct.String %0) inlinehint #0 {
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
define internal i32 @nqueens__anon_127(i32 %0, ptr align 8 dereferenceable(16) %1) #0 {
entry:
  %2 = getelementptr %struct.__closure_env_0, ptr %1, i32 0, i32 0
  %3 = load { ptr, ptr }, ptr %2, !tbaa !8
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
!4 = !{!"Function", !0, i64 0}
!5 = !{!"__closure_env_0", !4, i64 0}
!6 = !{!3, !1, i64 0}
!7 = !{!3, !2, i64 8}
!8 = !{!5, !4, i64 0}
