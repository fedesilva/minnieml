; ModuleID = 'SieveSafe'
target triple = "arm64-apple-macosx"
target datalayout = "e-m:o-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-n32:64-S128-Fn32"

; Native type definitions
%struct.Array = type { i32, ptr }
%struct.__closure_env_0 = type { i32 }
%struct.__closure_env_1 = type { i32 }
%struct.String = type { i32, i8* }
%struct.__closure_env_2 = type { { ptr, ptr } }

; String constants
@str.0 = private constant [43 x i8] c"Usage: sieve [limit between 2 and 10000000]", align 1
@str.1 = private constant [14 x i8] c"Primes found: ", align 1

; External functions
declare void @buffer_write_int(i8*, i32) #0
declare [2 x i64] @__clone_String([2 x i64]) #0
declare [2 x i64] @char_to_str(i8 signext) #0
declare void @buffer_write_byte(i8*, i32) #0
declare i32 @open_file_read([2 x i64]) #0
declare zeroext i1 @str_eq([2 x i64], [2 x i64]) #0
declare [2 x i64] @readline() #0
declare noalias i8* @rng_new(i32) #0
declare void @mml_free_raw(ptr) #0
declare [2 x i64] @mml_args_to_array(i32, ptr) #0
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
declare void @__mml_array_check(i32, i32) #0
declare i32 @__mml_int_divide(i32, i32) #0
declare void @buffer_writeln_int(i8*, i32) #0
declare [2 x i64] @int_to_str(i32) #0
declare i32 @str_to_int([2 x i64]) #0
declare void @__free_Rng(i8*) #0
declare void @buffer_write(i8*, [2 x i64]) #0
declare [2 x i64] @int8_to_str(i8 signext) #0
declare void @free(i8*) #0

define internal void @sievesafe_op.write.2(i8* %0, %struct.String %1) #0 {
entry:
  call void @sievesafe__anon_142(i8* %0, %struct.String %1)
  ret void
}

define internal void @sievesafe_op.writeln.2(i8* %0, %struct.String %1) #0 {
entry:
  call void @sievesafe__anon_143(i8* %0, %struct.String %1)
  ret void
}

define internal void @sievesafe_op.write_byte.2(i8* %0, i32 %1) #0 {
entry:
  call void @buffer_write_byte(i8* %0, i32 %1)
  ret void
}

define internal void @sievesafe_op.write_int.2(i8* %0, i32 %1) #0 {
entry:
  call void @buffer_write_int(i8* %0, i32 %1)
  ret void
}

define internal void @sievesafe_op.writeln_int.2(i8* %0, i32 %1) #0 {
entry:
  call void @buffer_writeln_int(i8* %0, i32 %1)
  ret void
}

define internal void @sievesafe_op.write_float.2(i8* %0, float %1) #0 {
entry:
  call void @buffer_write_float(i8* %0, float %1)
  ret void
}

define internal void @sievesafe_op.writeln_float.2(i8* %0, float %1) #0 {
entry:
  call void @buffer_writeln_float(i8* %0, float %1)
  ret void
}

define internal %struct.String @sievesafe_op.plus_plus.2(%struct.String %0, %struct.String %1) #0 {
entry:
  %2 = call %struct.String @sievesafe__anon_144(%struct.String %0, %struct.String %1)
  ret %struct.String %2
}

define internal i1 @sievesafe_op.and.2(i1 %0, { ptr, ptr } %1) #0 {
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

define internal i1 @sievesafe_op.or.2(i1 %0, { ptr, ptr } %1) #0 {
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

define internal %struct.String @sievesafe___mk_String(i32 %0, i8* %1) #0 {
entry:
  %2 = alloca %struct.String
  %3 = getelementptr %struct.String, %struct.String* %2, i32 0, i32 0
  store i32 %0, ptr %3, !tbaa !9
  %4 = getelementptr %struct.String, %struct.String* %2, i32 0, i32 1
  store i8* %1, ptr %4, !tbaa !10
  %5 = load %struct.String, ptr %2
  ret %struct.String %5
}

define internal void @sievesafe_init_sieve(%struct.Array %0, i32 %1, i32 %2) #0 {
entry:
  br label %loop.header
loop.header:
  %3 = phi %struct.Array [ %0, %entry ], [ %3, %tailrec.then.7 ]
  %4 = phi i32 [ %1, %entry ], [ %8, %tailrec.then.7 ]
  %5 = phi i32 [ %2, %entry ], [ %5, %tailrec.then.7 ]
  %6 = icmp slt i32 %4, %5
  br i1 %6, label %tailrec.then.7, label %tailrec.else.7
tailrec.then.7:
  call void @sievesafe_array_set__instance_15(%struct.Array %3, i32 %4, i32 1)
  %8 = add i32 %4, 1
  br label %loop.header
tailrec.else.7:
  ret void
}

define internal void @sievesafe_clear_multiples(%struct.Array %0, i32 %1, i32 %2, i32 %3) #0 {
entry:
  br label %loop.header
loop.header:
  %4 = phi %struct.Array [ %0, %entry ], [ %4, %tailrec.then.9 ]
  %5 = phi i32 [ %1, %entry ], [ %5, %tailrec.then.9 ]
  %6 = phi i32 [ %2, %entry ], [ %10, %tailrec.then.9 ]
  %7 = phi i32 [ %3, %entry ], [ %7, %tailrec.then.9 ]
  %8 = icmp slt i32 %6, %7
  br i1 %8, label %tailrec.then.9, label %tailrec.else.9
tailrec.then.9:
  call void @sievesafe_array_set__instance_15(%struct.Array %4, i32 %6, i32 0)
  %10 = add i32 %6, %5
  br label %loop.header
tailrec.else.9:
  ret void
}

define internal i32 @sievesafe_find_next_prime(%struct.Array %0, i32 %1, i32 %2) #0 {
entry:
  br label %loop.header
loop.header:
  %3 = phi %struct.Array [ %0, %entry ], [ %3, %tailrec.else.10 ]
  %4 = phi i32 [ %1, %entry ], [ %11, %tailrec.else.10 ]
  %5 = phi i32 [ %2, %entry ], [ %5, %tailrec.else.10 ]
  %6 = icmp sgt i32 %4, %5
  br i1 %6, label %tailrec.then.7, label %tailrec.else.7
tailrec.then.7:
  ret i32 0
tailrec.else.7:
  %8 = call i32 @sievesafe_array_get__instance_19(%struct.Array %3, i32 %4)
  %9 = icmp eq i32 %8, 1
  br i1 %9, label %tailrec.then.10, label %tailrec.else.10
tailrec.then.10:
  ret i32 %4
tailrec.else.10:
  %11 = add i32 %4, 1
  br label %loop.header
}

define internal void @sievesafe_sieve_loop(%struct.Array %0, i32 %1, i32 %2, i32 %3) #0 {
entry:
  br label %loop.header
loop.header:
  %4 = phi %struct.Array [ %0, %entry ], [ %4, %tailrec.then.14 ]
  %5 = phi i32 [ %1, %entry ], [ %19, %tailrec.then.14 ]
  %6 = phi i32 [ %2, %entry ], [ %6, %tailrec.then.14 ]
  %7 = phi i32 [ %3, %entry ], [ %7, %tailrec.then.14 ]
  %8 = icmp sle i32 %5, %6
  br i1 %8, label %tailrec.then.9, label %tailrec.else.9
tailrec.then.9:
  %10 = call i32 @__mml_int_divide(i32 %5, i32 2)
  %11 = call i32 @__mml_int_divide(i32 %6, i32 2)
  %12 = call i32 @sievesafe_find_next_prime(%struct.Array %4, i32 %10, i32 %11)
  %13 = icmp ne i32 %12, 0
  br i1 %13, label %tailrec.then.14, label %tailrec.else.14
tailrec.then.14:
  %15 = mul i32 %12, 2
  %16 = add i32 %15, 1
  %17 = mul i32 %16, %16
  %18 = call i32 @__mml_int_divide(i32 %17, i32 2)
  call void @sievesafe_clear_multiples(%struct.Array %4, i32 %16, i32 %18, i32 %7)
  %19 = add i32 %16, 2
  br label %loop.header
tailrec.else.14:
  ret void
tailrec.else.9:
  ret void
}

define internal i32 @sievesafe_count_loop(%struct.Array %0, i32 %1, i32 %2, i32 %3) #0 {
entry:
  br label %loop.header
loop.header:
  %4 = phi %struct.Array [ %0, %entry ], [ %4, %tailrec.then.9 ]
  %5 = phi i32 [ %1, %entry ], [ %11, %tailrec.then.9 ]
  %6 = phi i32 [ %2, %entry ], [ %6, %tailrec.then.9 ]
  %7 = phi i32 [ %3, %entry ], [ %12, %tailrec.then.9 ]
  %8 = icmp slt i32 %5, %6
  br i1 %8, label %tailrec.then.9, label %tailrec.else.9
tailrec.then.9:
  %10 = call i32 @sievesafe_array_get__instance_19(%struct.Array %4, i32 %5)
  %11 = add i32 %5, 1
  %12 = add i32 %7, %10
  br label %loop.header
tailrec.else.9:
  ret i32 %7
}

define internal i32 @sievesafe_count_primes(%struct.Array %0, i32 %1) #0 {
entry:
  %2 = call i32 @sievesafe_count_loop(%struct.Array %0, i32 0, i32 %1, i32 1)
  ret i32 %2
}

define internal i32 @sievesafe_isqrt(i32 %0, i32 %1) #0 {
entry:
  br label %loop.header
loop.header:
  %2 = phi i32 [ %0, %entry ], [ %2, %tailrec.then.8 ]
  %3 = phi i32 [ %1, %entry ], [ %6, %tailrec.then.8 ]
  %4 = call i32 @__mml_int_divide(i32 %2, i32 %3)
  %5 = add i32 %3, %4
  %6 = call i32 @__mml_int_divide(i32 %5, i32 2)
  %7 = icmp slt i32 %6, %3
  br i1 %7, label %tailrec.then.8, label %tailrec.else.8
tailrec.then.8:
  br label %loop.header
tailrec.else.8:
  ret i32 %3
}

define internal i32 @sievesafe_run_sieve(i32 %0) #0 {
entry:
  %1 = add i32 %0, 1
  %2 = call i32 @__mml_int_divide(i32 %1, i32 2)
  %3 = call %struct.Array @sievesafe_array_new__instance_22(i32 %2, { ptr, ptr } { ptr @sievesafe__anon_72, ptr null })
  call void @sievesafe_init_sieve(%struct.Array %3, i32 0, i32 %2)
  call void @sievesafe_array_set__instance_15(%struct.Array %3, i32 0, i32 0)
  %4 = call i32 @__mml_int_divide(i32 %0, i32 2)
  %5 = call i32 @sievesafe_isqrt(i32 %0, i32 %4)
  call void @sievesafe_sieve_loop(%struct.Array %3, i32 3, i32 %5, i32 %2)
  %6 = call i32 @sievesafe_count_primes(%struct.Array %3, i32 %2)
  call void @sievesafe___free_Array_AN22_007300740064006c00690062003a003a0074007900700065006400650066003a003a0049006e007400330032(%struct.Array %3)
  ret i32 %6
}

define i32 @sievesafe_main(%struct.Array %0) #0 {
entry:
  %1 = call i32 @sievesafe_length__instance_32(%struct.Array %0)
  %2 = icmp sgt i32 %1, 0
  br i1 %2, label %then3, label %else4
then3:
  %6 = call %struct.String @sievesafe_array_get__instance_29(%struct.Array %0, i32 0)
  %7 = call i32 @sievesafe__anon_146(%struct.String %6)
  br label %merge5
else4:
  br label %merge5
merge5:
  %8 = phi i32 [ %7, %then3 ], [ 10000000, %else4 ]
  %9 = icmp sgt i32 %1, 1
  %10 = alloca %struct.__closure_env_0
  %11 = getelementptr %struct.__closure_env_0, ptr %10, i32 0, i32 0
  store i32 %8, ptr %11, !tbaa !11
  %12 = insertvalue { ptr, ptr } undef, ptr @sievesafe__anon_74, 0
  %13 = insertvalue { ptr, ptr } %12, ptr %10, 1
  %14 = call i1 @sievesafe_op.or.2(i1 %9, { ptr, ptr } %13)
  %15 = alloca %struct.__closure_env_1
  %16 = getelementptr %struct.__closure_env_1, ptr %15, i32 0, i32 0
  store i32 %8, ptr %16, !tbaa !12
  %17 = insertvalue { ptr, ptr } undef, ptr @sievesafe__anon_75, 0
  %18 = insertvalue { ptr, ptr } %17, ptr %15, 1
  %19 = call i1 @sievesafe_op.or.2(i1 %14, { ptr, ptr } %18)
  br i1 %19, label %then20, label %else21
then20:
  %23 = getelementptr [43 x i8], [43 x i8]* @str.0, i64 0, i64 0
  %24 = insertvalue %struct.String undef, i32 43, 0
  %25 = insertvalue %struct.String %24, ptr %23, 1
  call void @sievesafe__anon_149(%struct.String %25)
  br label %merge22
else21:
  %26 = call i32 @sievesafe_run_sieve(i32 %8)
  %27 = getelementptr [14 x i8], [14 x i8]* @str.1, i64 0, i64 0
  %28 = insertvalue %struct.String undef, i32 14, 0
  %29 = insertvalue %struct.String %28, ptr %27, 1
  %30 = call %struct.String @sievesafe__anon_150(i32 %26)
  %31 = call %struct.String @sievesafe_op.plus_plus.2(%struct.String %29, %struct.String %30)
  call void @sievesafe__anon_151(%struct.String %30)
  call void @sievesafe__anon_149(%struct.String %31)
  call void @sievesafe__anon_151(%struct.String %31)
  br label %merge22
merge22:
  %32 = phi i32 [ 1, %then20 ], [ 0, %else21 ]
  ret i32 %32
}

define internal %struct.String @sievesafe___instance_110_op.caret.1(%struct.String %0) #0 {
entry:
  %1 = call %struct.String @sievesafe__anon_152(%struct.String %0)
  ret %struct.String %1
}

define internal i8* @sievesafe___instance_111_op.caret.1(i8* %0) #0 {
entry:
  %1 = call i8* @__clone_Buffer(i8* %0)
  ret i8* %1
}

define internal i8* @sievesafe___instance_112_op.caret.1(i8* %0) #0 {
entry:
  %1 = call i8* @__clone_Rng(i8* %0)
  ret i8* %1
}

define internal void @sievesafe_array_set__instance_15(%struct.Array %0, i32 %1, i32 %2) #1 {
entry:
  %length = extractvalue %struct.Array %0, 0
  %source = extractvalue %struct.Array %0, 1
  call void @__mml_array_check(i32 %length, i32 %1)
  %slot = getelementptr inbounds i32, ptr %source, i32 %1
  store i32 %2, ptr %slot
  ret void
}

define internal i32 @sievesafe_array_get__instance_19(%struct.Array %0, i32 %1) #1 {
entry:
  %length = extractvalue %struct.Array %0, 0
  %source = extractvalue %struct.Array %0, 1
  call void @__mml_array_check(i32 %length, i32 %1)
  %slot = getelementptr inbounds i32, ptr %source, i32 %1
  %old = load i32, ptr %slot
  ret i32 %old
}

define internal %struct.Array @sievesafe_array_new__instance_22(i32 %0, { ptr, ptr } %1) #0 {
entry:
  %2 = alloca %struct.__closure_env_2
  %3 = getelementptr %struct.__closure_env_2, ptr %2, i32 0, i32 0
  store { ptr, ptr } %1, ptr %3, !tbaa !13
  %4 = insertvalue { ptr, ptr } undef, ptr @sievesafe__anon_133, 0
  %5 = insertvalue { ptr, ptr } %4, ptr %2, 1
  %6 = call %struct.Array @sievesafe_array_init__instance_25(i32 %0, { ptr, ptr } %5)
  ret %struct.Array %6
}

define internal %struct.Array @sievesafe_array_init__instance_25(i32 %0, { ptr, ptr } %1) #1 {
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

define internal %struct.String @sievesafe_array_get__instance_29(%struct.Array %0, i32 %1) #1 {
entry:
  %length = extractvalue %struct.Array %0, 0
  %source = extractvalue %struct.Array %0, 1
  call void @__mml_array_check(i32 %length, i32 %1)
  %slot = getelementptr inbounds %struct.String, ptr %source, i32 %1
  %old = load %struct.String, ptr %slot
  ret %struct.String %old
}

define internal i32 @sievesafe_length__instance_32(%struct.Array %0) #1 {
entry:
  %length = extractvalue %struct.Array %0, 0
  ret i32 %length
}

define internal %struct.Array @sievesafe___clone_Array_AN22_007300740064006c00690062003a003a0074007900700065006400650066003a003a0049006e007400330032(%struct.Array %0) #0 {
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

define internal %struct.Array @sievesafe___clone_Array_AN23_007300740064006c00690062003a003a0074007900700065006400650066003a003a0053007400720069006e0067(%struct.Array %0) #0 {
entry:
  %length = extractvalue %struct.Array %0, 0
  %source = extractvalue %struct.Array %0, 1
  %data = call noalias ptr @__mml_array_allocate(i32 %length, i64 16, i64 8)
  %header = insertvalue %struct.Array undef, i32 %length, 0
  %array = insertvalue %struct.Array %header, ptr %data, 1
  %empty = icmp eq i32 %length, 0
  br i1 %empty, label %done, label %visit
visit:
  %i = phi i32 [ 0, %entry ], [ %next, %advance ]
  %slot = getelementptr inbounds %struct.String, ptr %source, i32 %i
  %old = load %struct.String, ptr %slot
  %1 = call %struct.String @sievesafe___instance_110_op.caret.1(%struct.String %old)
  %dst = getelementptr inbounds %struct.String, ptr %data, i32 %i
  store %struct.String %1, ptr %dst
  br label %advance
advance:
  %next = add nuw nsw i32 %i, 1
  %more = icmp ult i32 %next, %length
  br i1 %more, label %visit, label %done
done:
  ret %struct.Array %array
}

define internal void @sievesafe___free_Array_AN22_007300740064006c00690062003a003a0074007900700065006400650066003a003a0049006e007400330032(%struct.Array %0) #0 {
entry:
  %length = extractvalue %struct.Array %0, 0
  %source = extractvalue %struct.Array %0, 1
  call void @mml_free_raw(ptr %source)
  ret void
}

define internal void @sievesafe___free_Array_AN23_007300740064006c00690062003a003a0074007900700065006400650066003a003a0053007400720069006e0067(%struct.Array %0) #0 {
entry:
  %length = extractvalue %struct.Array %0, 0
  %source = extractvalue %struct.Array %0, 1
  %empty = icmp eq i32 %length, 0
  br i1 %empty, label %done, label %visit
visit:
  %i = phi i32 [ 0, %entry ], [ %next, %advance ]
  %slot = getelementptr inbounds %struct.String, ptr %source, i32 %i
  %old = load %struct.String, ptr %slot
  call void @sievesafe__anon_151(%struct.String %old)
  br label %advance
advance:
  %next = add nuw nsw i32 %i, 1
  %more = icmp ult i32 %next, %length
  br i1 %more, label %visit, label %done
done:
  call void @mml_free_raw(ptr %source)
  ret void
}

define internal void @sievesafe___free_closure(ptr %0) #0 {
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
  %2 = call %struct.Array @sievesafe__anon_154(i32 %0, ptr %1)
  %3 = call i32 @sievesafe_main(%struct.Array %2)
  call void @mml_sys_flush()
  call void @sievesafe___free_Array_AN23_007300740064006c00690062003a003a0074007900700065006400650066003a003a0053007400720069006e0067(%struct.Array %2)
  ret i32 %3
}

define internal void @sievesafe__anon_142(i8* %0, %struct.String %1) inlinehint #0 {
entry:
  %2 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %2, align 8
  store %struct.String %1, ptr %2
  %3 = load [2 x i64], ptr %2, align 1
  call void @buffer_write(i8* %0, [2 x i64] %3)
  ret void
}
define internal void @sievesafe__anon_143(i8* %0, %struct.String %1) inlinehint #0 {
entry:
  %2 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %2, align 8
  store %struct.String %1, ptr %2
  %3 = load [2 x i64], ptr %2, align 1
  call void @buffer_writeln(i8* %0, [2 x i64] %3)
  ret void
}
define internal %struct.String @sievesafe__anon_144(%struct.String %0, %struct.String %1) inlinehint #0 {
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
define internal i32 @sievesafe__anon_72(ptr %0) #0 {
entry:
  ret i32 0
}
define internal i32 @sievesafe__anon_146(%struct.String %0) inlinehint #0 {
entry:
  %1 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %1, align 8
  store %struct.String %0, ptr %1
  %2 = load [2 x i64], ptr %1, align 1
  %3 = call i32 @str_to_int([2 x i64] %2)
  ret i32 %3
}
define internal i1 @sievesafe__anon_74(ptr align 4 dereferenceable(4) %0) #0 {
entry:
  %1 = getelementptr %struct.__closure_env_0, ptr %0, i32 0, i32 0
  %2 = load i32, ptr %1, !tbaa !11
  %3 = icmp slt i32 %2, 2
  ret i1 %3
}
define internal i1 @sievesafe__anon_75(ptr align 4 dereferenceable(4) %0) #0 {
entry:
  %1 = getelementptr %struct.__closure_env_1, ptr %0, i32 0, i32 0
  %2 = load i32, ptr %1, !tbaa !12
  %3 = icmp sgt i32 %2, 10000000
  ret i1 %3
}
define internal void @sievesafe__anon_149(%struct.String %0) inlinehint #0 {
entry:
  %1 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %1, align 8
  store %struct.String %0, ptr %1
  %2 = load [2 x i64], ptr %1, align 1
  call void @println([2 x i64] %2)
  ret void
}
define internal %struct.String @sievesafe__anon_150(i32 %0) inlinehint #0 {
entry:
  %1 = call [2 x i64] @int_to_str(i32 %0)
  %2 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %2, align 8
  store [2 x i64] %1, ptr %2, align 1
  %3 = load %struct.String, ptr %2
  ret %struct.String %3
}
define internal void @sievesafe__anon_151(%struct.String %0) inlinehint #0 {
entry:
  %1 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %1, align 8
  store %struct.String %0, ptr %1
  %2 = load [2 x i64], ptr %1, align 1
  call void @__free_String([2 x i64] %2)
  ret void
}
define internal %struct.String @sievesafe__anon_152(%struct.String %0) inlinehint #0 {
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
define internal i32 @sievesafe__anon_133(i32 %0, ptr align 8 dereferenceable(16) %1) #0 {
entry:
  %2 = getelementptr %struct.__closure_env_2, ptr %1, i32 0, i32 0
  %3 = load { ptr, ptr }, ptr %2, !tbaa !13
  %4 = extractvalue { ptr, ptr } %3, 0
  %5 = extractvalue { ptr, ptr } %3, 1
  %6 = call i32 %4(ptr %5)
  ret i32 %6
}
define internal %struct.Array @sievesafe__anon_154(i32 %0, ptr %1) inlinehint #0 {
entry:
  %2 = call [2 x i64] @mml_args_to_array(i32 %0, ptr %1)
  %3 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %3, align 8
  store [2 x i64] %2, ptr %3, align 1
  %4 = load %struct.Array, ptr %3
  ret %struct.Array %4
}

attributes #0 = { "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #1 = { inlinehint "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }

; TBAA Metadata
!0 = !{!"MML TBAA Root"}
!1 = !{!"Int32", !0, i64 0}
!2 = !{!"CharPtr", !0, i64 0}
!3 = !{!"String", !1, i64 0, !2, i64 8}
!4 = !{!"Int", !0, i64 0}
!5 = !{!"__closure_env_0", !4, i64 0}
!6 = !{!"__closure_env_1", !4, i64 0}
!7 = !{!"Function", !0, i64 0}
!8 = !{!"__closure_env_2", !7, i64 0}
!9 = !{!3, !1, i64 0}
!10 = !{!3, !2, i64 8}
!11 = !{!5, !4, i64 0}
!12 = !{!6, !4, i64 0}
!13 = !{!8, !7, i64 0}
