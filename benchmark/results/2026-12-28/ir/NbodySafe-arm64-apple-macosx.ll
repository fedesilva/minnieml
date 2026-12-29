; ModuleID = 'NbodySafe'
target triple = "arm64-apple-macosx"
target datalayout = "e-m:o-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-n32:64-S128-Fn32"

; Native type definitions
%struct.Array = type { i32, ptr }
%struct.String = type { i32, i8* }
%struct.Body = type { double, double, double, double, double, double, double }

; String constants
@str.0 = private constant [47 x i8] c"Usage: nbody-safe <nonnegative iteration count>", align 1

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

define internal void @nbodysafe_op.write.2(i8* %0, %struct.String %1) #0 {
entry:
  call void @nbodysafe__anon_141(i8* %0, %struct.String %1)
  ret void
}

define internal void @nbodysafe_op.writeln.2(i8* %0, %struct.String %1) #0 {
entry:
  call void @nbodysafe__anon_142(i8* %0, %struct.String %1)
  ret void
}

define internal void @nbodysafe_op.write_byte.2(i8* %0, i32 %1) #0 {
entry:
  call void @buffer_write_byte(i8* %0, i32 %1)
  ret void
}

define internal void @nbodysafe_op.write_int.2(i8* %0, i32 %1) #0 {
entry:
  call void @buffer_write_int(i8* %0, i32 %1)
  ret void
}

define internal void @nbodysafe_op.writeln_int.2(i8* %0, i32 %1) #0 {
entry:
  call void @buffer_writeln_int(i8* %0, i32 %1)
  ret void
}

define internal void @nbodysafe_op.write_float.2(i8* %0, float %1) #0 {
entry:
  call void @buffer_write_float(i8* %0, float %1)
  ret void
}

define internal void @nbodysafe_op.writeln_float.2(i8* %0, float %1) #0 {
entry:
  call void @buffer_writeln_float(i8* %0, float %1)
  ret void
}

define internal %struct.String @nbodysafe_op.plus_plus.2(%struct.String %0, %struct.String %1) #0 {
entry:
  %2 = call %struct.String @nbodysafe__anon_143(%struct.String %0, %struct.String %1)
  ret %struct.String %2
}

define internal i1 @nbodysafe_op.and.2(i1 %0, { ptr, ptr } %1) #0 {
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

define internal i1 @nbodysafe_op.or.2(i1 %0, { ptr, ptr } %1) #0 {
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

define internal %struct.String @nbodysafe___mk_String(i32 %0, i8* %1) #0 {
entry:
  %2 = alloca %struct.String
  %3 = getelementptr %struct.String, %struct.String* %2, i32 0, i32 0
  store i32 %0, ptr %3, !tbaa !6
  %4 = getelementptr %struct.String, %struct.String* %2, i32 0, i32 1
  store i8* %1, ptr %4, !tbaa !7
  %5 = load %struct.String, ptr %2
  ret %struct.String %5
}

define i32 @nbodysafe_main(%struct.Array %0) #0 {
entry:
  %1 = call i32 @nbodysafe_length__instance_25(%struct.Array %0)
  %2 = icmp eq i32 %1, 1
  br i1 %2, label %then3, label %else4
then3:
  %6 = call %struct.String @nbodysafe_array_get__instance_27(%struct.Array %0, i32 0)
  %7 = call i32 @nbodysafe__anon_144(%struct.String %6)
  br label %merge5
else4:
  %8 = sub i32 0, 1
  br label %merge5
merge5:
  %9 = phi i32 [ %7, %then3 ], [ %8, %else4 ]
  %10 = icmp slt i32 %9, 0
  br i1 %10, label %then11, label %else12
then11:
  %14 = getelementptr [47 x i8], [47 x i8]* @str.0, i64 0, i64 0
  %15 = insertvalue %struct.String undef, i32 47, 0
  %16 = insertvalue %struct.String %15, ptr %14, 1
  call void @nbodysafe__anon_145(%struct.String %16)
  br label %merge13
else12:
  %17 = call %struct.Array @nbodysafe_make_bodies()
  call void @nbodysafe_offset_momentum(%struct.Array %17, i32 0, double 0x0000000000000000, double 0x0000000000000000, double 0x0000000000000000)
  %18 = call double @nbodysafe_energy(%struct.Array %17, i32 0, double 0x0000000000000000)
  %19 = call %struct.String @nbodysafe__anon_146(double %18, i32 9)
  call void @nbodysafe__anon_145(%struct.String %19)
  call void @nbodysafe__anon_147(%struct.String %19)
  call void @nbodysafe_simulate(%struct.Array %17, i32 %9)
  %20 = call double @nbodysafe_energy(%struct.Array %17, i32 0, double 0x0000000000000000)
  %21 = call %struct.String @nbodysafe__anon_146(double %20, i32 9)
  call void @nbodysafe__anon_145(%struct.String %21)
  call void @nbodysafe__anon_147(%struct.String %21)
  call void @nbodysafe___free_Array_AN27_004e0062006f006400790053006100660065003a003a0074007900700065007300740072007500630074003a003a0042006f00640079(%struct.Array %17)
  br label %merge13
merge13:
  %22 = phi i32 [ 1, %then11 ], [ 0, %else12 ]
  ret i32 %22
}

@nbodysafe_pi = internal global double zeroinitializer
define internal void @_init_global_nbodysafe_pi() #0 {
entry:
  store double 0x400921FB54442D18, ptr @nbodysafe_pi
  ret void
}

@nbodysafe_solar_mass = internal global double zeroinitializer
define internal void @_init_global_nbodysafe_solar_mass() #0 {
entry:
  %0 = load double, ptr @nbodysafe_pi, !tbaa !8
  %1 = fmul double 0x4010000000000000, %0
  %2 = load double, ptr @nbodysafe_pi, !tbaa !8
  %3 = fmul double %1, %2
  store double %3, ptr @nbodysafe_solar_mass
  ret void
}

@nbodysafe_days_per_year = internal global double zeroinitializer
define internal void @_init_global_nbodysafe_days_per_year() #0 {
entry:
  store double 0x4076D3D70A3D70A4, ptr @nbodysafe_days_per_year
  ret void
}

@nbodysafe_dt = internal global double zeroinitializer
define internal void @_init_global_nbodysafe_dt() #0 {
entry:
  store double 0x3F847AE147AE147B, ptr @nbodysafe_dt
  ret void
}

define internal %struct.Body @nbodysafe___mk_Body(double %0, double %1, double %2, double %3, double %4, double %5, double %6) #0 {
entry:
  %7 = alloca %struct.Body
  %8 = getelementptr %struct.Body, %struct.Body* %7, i32 0, i32 0
  store double %0, ptr %8, !tbaa !9
  %9 = getelementptr %struct.Body, %struct.Body* %7, i32 0, i32 1
  store double %1, ptr %9, !tbaa !10
  %10 = getelementptr %struct.Body, %struct.Body* %7, i32 0, i32 2
  store double %2, ptr %10, !tbaa !11
  %11 = getelementptr %struct.Body, %struct.Body* %7, i32 0, i32 3
  store double %3, ptr %11, !tbaa !12
  %12 = getelementptr %struct.Body, %struct.Body* %7, i32 0, i32 4
  store double %4, ptr %12, !tbaa !13
  %13 = getelementptr %struct.Body, %struct.Body* %7, i32 0, i32 5
  store double %5, ptr %13, !tbaa !14
  %14 = getelementptr %struct.Body, %struct.Body* %7, i32 0, i32 6
  store double %6, ptr %14, !tbaa !15
  %15 = load %struct.Body, ptr %7
  ret %struct.Body %15
}

define internal void @nbodysafe_simulate(%struct.Array %0, i32 %1) #0 {
entry:
  br label %loop.header
loop.header:
  %2 = phi %struct.Array [ %0, %entry ], [ %2, %tailrec.then.5 ]
  %3 = phi i32 [ %1, %entry ], [ %6, %tailrec.then.5 ]
  %4 = icmp sgt i32 %3, 0
  br i1 %4, label %tailrec.then.5, label %tailrec.else.5
tailrec.then.5:
  call void @nbodysafe_advance_velocities(%struct.Array %2, i32 0)
  call void @nbodysafe_advance_positions(%struct.Array %2, i32 0)
  %6 = sub i32 %3, 1
  br label %loop.header
tailrec.else.5:
  ret void
}

define internal double @nbodysafe_energy(%struct.Array %0, i32 %1, double %2) #0 {
entry:
  br label %loop.header
loop.header:
  %3 = phi %struct.Array [ %0, %entry ], [ %3, %tailrec.then.8 ]
  %4 = phi i32 [ %1, %entry ], [ %20, %tailrec.then.8 ]
  %5 = phi double [ %2, %entry ], [ %19, %tailrec.then.8 ]
  %6 = call i32 @nbodysafe_length__instance_30(%struct.Array %3)
  %7 = icmp slt i32 %4, %6
  br i1 %7, label %tailrec.then.8, label %tailrec.else.8
tailrec.then.8:
  %9 = call %struct.Body @nbodysafe_array_get__instance_32(%struct.Array %3, i32 %4)
  %10 = extractvalue %struct.Body %9, 6
  %11 = fmul double 0x3FE0000000000000, %10
  %12 = extractvalue %struct.Body %9, 3
  %13 = extractvalue %struct.Body %9, 4
  %14 = extractvalue %struct.Body %9, 5
  %15 = call double @nbodysafe_length_squared(double %12, double %13, double %14)
  %16 = fmul double %11, %15
  %17 = add i32 %4, 1
  %18 = fadd double %5, %16
  %19 = call double @nbodysafe_pair_energy(%struct.Array %3, i32 %4, i32 %17, double %18)
  %20 = add i32 %4, 1
  br label %loop.header
tailrec.else.8:
  ret double %5
}

define internal void @nbodysafe_offset_momentum(%struct.Array %0, i32 %1, double %2, double %3, double %4) #0 {
entry:
  br label %loop.header
loop.header:
  %5 = phi %struct.Array [ %0, %entry ], [ %5, %tailrec.then.12 ]
  %6 = phi i32 [ %1, %entry ], [ %14, %tailrec.then.12 ]
  %7 = phi double [ %2, %entry ], [ %18, %tailrec.then.12 ]
  %8 = phi double [ %3, %entry ], [ %22, %tailrec.then.12 ]
  %9 = phi double [ %4, %entry ], [ %26, %tailrec.then.12 ]
  %10 = call i32 @nbodysafe_length__instance_30(%struct.Array %5)
  %11 = icmp slt i32 %6, %10
  br i1 %11, label %tailrec.then.12, label %tailrec.else.12
tailrec.then.12:
  %13 = call %struct.Body @nbodysafe_array_get__instance_32(%struct.Array %5, i32 %6)
  %14 = add i32 %6, 1
  %15 = extractvalue %struct.Body %13, 3
  %16 = extractvalue %struct.Body %13, 6
  %17 = fmul double %15, %16
  %18 = fadd double %7, %17
  %19 = extractvalue %struct.Body %13, 4
  %20 = extractvalue %struct.Body %13, 6
  %21 = fmul double %19, %20
  %22 = fadd double %8, %21
  %23 = extractvalue %struct.Body %13, 5
  %24 = extractvalue %struct.Body %13, 6
  %25 = fmul double %23, %24
  %26 = fadd double %9, %25
  br label %loop.header
tailrec.else.12:
  %27 = call %struct.Body @nbodysafe_array_get__instance_32(%struct.Array %5, i32 0)
  %28 = extractvalue %struct.Body %27, 0
  %29 = extractvalue %struct.Body %27, 1
  %30 = extractvalue %struct.Body %27, 2
  %31 = fsub double 0.0, %7
  %32 = load double, ptr @nbodysafe_solar_mass, !tbaa !8
  %33 = fdiv double %31, %32
  %34 = fsub double 0.0, %8
  %35 = load double, ptr @nbodysafe_solar_mass, !tbaa !8
  %36 = fdiv double %34, %35
  %37 = fsub double 0.0, %9
  %38 = load double, ptr @nbodysafe_solar_mass, !tbaa !8
  %39 = fdiv double %37, %38
  %40 = extractvalue %struct.Body %27, 6
  %41 = call %struct.Body @nbodysafe___mk_Body(double %28, double %29, double %30, double %33, double %36, double %39, double %40)
  call void @nbodysafe_array_set__instance_35(%struct.Array %5, i32 0, %struct.Body %41)
  ret void
}

define internal %struct.Array @nbodysafe_make_bodies() #0 {
entry:
  %0 = load double, ptr @nbodysafe_solar_mass, !tbaa !8
  %1 = call %struct.Body @nbodysafe___mk_Body(double 0x0000000000000000, double 0x0000000000000000, double 0x0000000000000000, double 0x0000000000000000, double 0x0000000000000000, double 0x0000000000000000, double %0)
  %2 = fsub double 0.0, 0x3FF290ABC01FDB7C
  %3 = fsub double 0.0, 0x3FBA86F96C25EBF0
  %4 = load double, ptr @nbodysafe_days_per_year, !tbaa !8
  %5 = fmul double 0x3F5B32DDB8EC9209, %4
  %6 = load double, ptr @nbodysafe_days_per_year, !tbaa !8
  %7 = fmul double 0x3F7F88FF93F670B6, %6
  %8 = fsub double 0.0, 0x3F12199946DEBD80
  %9 = load double, ptr @nbodysafe_days_per_year, !tbaa !8
  %10 = fmul double %8, %9
  %11 = load double, ptr @nbodysafe_solar_mass, !tbaa !8
  %12 = fmul double 0x3F4F49601333C135, %11
  %13 = call %struct.Body @nbodysafe___mk_Body(double 0x40135DA0343CD92C, double %2, double %3, double %5, double %7, double %10, double %12)
  %14 = fsub double 0.0, 0x3FD9D353E1EB467C
  %15 = fsub double 0.0, 0x3F66ABB60A8E1D76
  %16 = load double, ptr @nbodysafe_days_per_year, !tbaa !8
  %17 = fmul double %15, %16
  %18 = load double, ptr @nbodysafe_days_per_year, !tbaa !8
  %19 = fmul double 0x3F747956257578B8, %18
  %20 = load double, ptr @nbodysafe_days_per_year, !tbaa !8
  %21 = fmul double 0x3EF829379CAD4AC0, %20
  %22 = load double, ptr @nbodysafe_solar_mass, !tbaa !8
  %23 = fmul double 0x3F32BC5EEFF5E6F8, %22
  %24 = call %struct.Body @nbodysafe___mk_Body(double 0x4020AFCDC332CA67, double 0x40107FCB31DE01B0, double %14, double %17, double %19, double %21, double %23)
  %25 = fsub double 0.0, 0x402E38E8D626667E
  %26 = fsub double 0.0, 0x3FCC9557BE257DA0
  %27 = load double, ptr @nbodysafe_days_per_year, !tbaa !8
  %28 = fmul double 0x3F6849383E87D954, %27
  %29 = load double, ptr @nbodysafe_days_per_year, !tbaa !8
  %30 = fmul double 0x3F637C044AC0ACE1, %29
  %31 = fsub double 0.0, 0x3EFF1983FEDBFAA0
  %32 = load double, ptr @nbodysafe_days_per_year, !tbaa !8
  %33 = fmul double %31, %32
  %34 = load double, ptr @nbodysafe_solar_mass, !tbaa !8
  %35 = fmul double 0x3F06E44607A13BD6, %34
  %36 = call %struct.Body @nbodysafe___mk_Body(double 0x4029C9EACEA7D9CF, double %25, double %26, double %28, double %30, double %33, double %35)
  %37 = fsub double 0.0, 0x4039EB5833C8A220
  %38 = load double, ptr @nbodysafe_days_per_year, !tbaa !8
  %39 = fmul double 0x3F65F5C9E51B4320, %38
  %40 = load double, ptr @nbodysafe_days_per_year, !tbaa !8
  %41 = fmul double 0x3F5AAD5736999D88, %40
  %42 = fsub double 0.0, 0x3F18F2070B7F9750
  %43 = load double, ptr @nbodysafe_days_per_year, !tbaa !8
  %44 = fmul double %42, %43
  %45 = load double, ptr @nbodysafe_solar_mass, !tbaa !8
  %46 = fmul double 0x3F0B0213CA2D0EEC, %45
  %47 = call %struct.Body @nbodysafe___mk_Body(double 0x402EC267A905572A, double %37, double 0x3FC6F1F393ABE540, double %39, double %41, double %44, double %46)
  %48 = call %struct.Array @nbodysafe___array_literal_5__instance_39(%struct.Body %1, %struct.Body %13, %struct.Body %24, %struct.Body %36, %struct.Body %47)
  ret %struct.Array %48
}

define internal void @nbodysafe_advance_velocities(%struct.Array %0, i32 %1) #0 {
entry:
  br label %loop.header
loop.header:
  %2 = phi %struct.Array [ %0, %entry ], [ %2, %tailrec.then.6 ]
  %3 = phi i32 [ %1, %entry ], [ %8, %tailrec.then.6 ]
  %4 = call i32 @nbodysafe_length__instance_30(%struct.Array %2)
  %5 = icmp slt i32 %3, %4
  br i1 %5, label %tailrec.then.6, label %tailrec.else.6
tailrec.then.6:
  %7 = add i32 %3, 1
  call void @nbodysafe_advance_pairs(%struct.Array %2, i32 %3, i32 %7)
  %8 = add i32 %3, 1
  br label %loop.header
tailrec.else.6:
  ret void
}

define internal void @nbodysafe_advance_positions(%struct.Array %0, i32 %1) #0 {
entry:
  br label %loop.header
loop.header:
  %2 = phi %struct.Array [ %0, %entry ], [ %2, %tailrec.then.6 ]
  %3 = phi i32 [ %1, %entry ], [ %28, %tailrec.then.6 ]
  %4 = call i32 @nbodysafe_length__instance_30(%struct.Array %2)
  %5 = icmp slt i32 %3, %4
  br i1 %5, label %tailrec.then.6, label %tailrec.else.6
tailrec.then.6:
  %7 = call %struct.Body @nbodysafe_array_get__instance_32(%struct.Array %2, i32 %3)
  %8 = extractvalue %struct.Body %7, 0
  %9 = load double, ptr @nbodysafe_dt, !tbaa !8
  %10 = extractvalue %struct.Body %7, 3
  %11 = fmul double %9, %10
  %12 = fadd double %8, %11
  %13 = extractvalue %struct.Body %7, 1
  %14 = load double, ptr @nbodysafe_dt, !tbaa !8
  %15 = extractvalue %struct.Body %7, 4
  %16 = fmul double %14, %15
  %17 = fadd double %13, %16
  %18 = extractvalue %struct.Body %7, 2
  %19 = load double, ptr @nbodysafe_dt, !tbaa !8
  %20 = extractvalue %struct.Body %7, 5
  %21 = fmul double %19, %20
  %22 = fadd double %18, %21
  %23 = extractvalue %struct.Body %7, 3
  %24 = extractvalue %struct.Body %7, 4
  %25 = extractvalue %struct.Body %7, 5
  %26 = extractvalue %struct.Body %7, 6
  %27 = call %struct.Body @nbodysafe___mk_Body(double %12, double %17, double %22, double %23, double %24, double %25, double %26)
  call void @nbodysafe_array_set__instance_35(%struct.Array %2, i32 %3, %struct.Body %27)
  %28 = add i32 %3, 1
  br label %loop.header
tailrec.else.6:
  ret void
}

define internal void @nbodysafe_advance_pairs(%struct.Array %0, i32 %1, i32 %2) #0 {
entry:
  br label %loop.header
loop.header:
  %3 = phi %struct.Array [ %0, %entry ], [ %3, %tailrec.then.8 ]
  %4 = phi i32 [ %1, %entry ], [ %4, %tailrec.then.8 ]
  %5 = phi i32 [ %2, %entry ], [ %65, %tailrec.then.8 ]
  %6 = call i32 @nbodysafe_length__instance_30(%struct.Array %3)
  %7 = icmp slt i32 %5, %6
  br i1 %7, label %tailrec.then.8, label %tailrec.else.8
tailrec.then.8:
  %9 = call %struct.Body @nbodysafe_array_get__instance_32(%struct.Array %3, i32 %4)
  %10 = call %struct.Body @nbodysafe_array_get__instance_32(%struct.Array %3, i32 %5)
  %11 = extractvalue %struct.Body %9, 0
  %12 = extractvalue %struct.Body %10, 0
  %13 = fsub double %11, %12
  %14 = extractvalue %struct.Body %9, 1
  %15 = extractvalue %struct.Body %10, 1
  %16 = fsub double %14, %15
  %17 = extractvalue %struct.Body %9, 2
  %18 = extractvalue %struct.Body %10, 2
  %19 = fsub double %17, %18
  %20 = call double @nbodysafe_length_squared(double %13, double %16, double %19)
  %21 = load double, ptr @nbodysafe_dt, !tbaa !8
  %22 = call double @llvm.sqrt.f64(double %20)
  %23 = fmul double %20, %22
  %24 = fdiv double %21, %23
  %25 = extractvalue %struct.Body %9, 0
  %26 = extractvalue %struct.Body %9, 1
  %27 = extractvalue %struct.Body %9, 2
  %28 = extractvalue %struct.Body %9, 3
  %29 = extractvalue %struct.Body %10, 6
  %30 = fmul double %13, %29
  %31 = fmul double %30, %24
  %32 = fsub double %28, %31
  %33 = extractvalue %struct.Body %9, 4
  %34 = extractvalue %struct.Body %10, 6
  %35 = fmul double %16, %34
  %36 = fmul double %35, %24
  %37 = fsub double %33, %36
  %38 = extractvalue %struct.Body %9, 5
  %39 = extractvalue %struct.Body %10, 6
  %40 = fmul double %19, %39
  %41 = fmul double %40, %24
  %42 = fsub double %38, %41
  %43 = extractvalue %struct.Body %9, 6
  %44 = call %struct.Body @nbodysafe___mk_Body(double %25, double %26, double %27, double %32, double %37, double %42, double %43)
  %45 = extractvalue %struct.Body %10, 0
  %46 = extractvalue %struct.Body %10, 1
  %47 = extractvalue %struct.Body %10, 2
  %48 = extractvalue %struct.Body %10, 3
  %49 = extractvalue %struct.Body %9, 6
  %50 = fmul double %13, %49
  %51 = fmul double %50, %24
  %52 = fadd double %48, %51
  %53 = extractvalue %struct.Body %10, 4
  %54 = extractvalue %struct.Body %9, 6
  %55 = fmul double %16, %54
  %56 = fmul double %55, %24
  %57 = fadd double %53, %56
  %58 = extractvalue %struct.Body %10, 5
  %59 = extractvalue %struct.Body %9, 6
  %60 = fmul double %19, %59
  %61 = fmul double %60, %24
  %62 = fadd double %58, %61
  %63 = extractvalue %struct.Body %10, 6
  %64 = call %struct.Body @nbodysafe___mk_Body(double %45, double %46, double %47, double %52, double %57, double %62, double %63)
  call void @nbodysafe_array_set__instance_35(%struct.Array %3, i32 %4, %struct.Body %44)
  call void @nbodysafe_array_set__instance_35(%struct.Array %3, i32 %5, %struct.Body %64)
  %65 = add i32 %5, 1
  br label %loop.header
tailrec.else.8:
  ret void
}

define internal double @nbodysafe_pair_energy(%struct.Array %0, i32 %1, i32 %2, double %3) #0 {
entry:
  br label %loop.header
loop.header:
  %4 = phi %struct.Array [ %0, %entry ], [ %4, %tailrec.then.10 ]
  %5 = phi i32 [ %1, %entry ], [ %5, %tailrec.then.10 ]
  %6 = phi i32 [ %2, %entry ], [ %24, %tailrec.then.10 ]
  %7 = phi double [ %3, %entry ], [ %29, %tailrec.then.10 ]
  %8 = call i32 @nbodysafe_length__instance_30(%struct.Array %4)
  %9 = icmp slt i32 %6, %8
  br i1 %9, label %tailrec.then.10, label %tailrec.else.10
tailrec.then.10:
  %11 = call %struct.Body @nbodysafe_array_get__instance_32(%struct.Array %4, i32 %5)
  %12 = call %struct.Body @nbodysafe_array_get__instance_32(%struct.Array %4, i32 %6)
  %13 = extractvalue %struct.Body %11, 0
  %14 = extractvalue %struct.Body %12, 0
  %15 = fsub double %13, %14
  %16 = extractvalue %struct.Body %11, 1
  %17 = extractvalue %struct.Body %12, 1
  %18 = fsub double %16, %17
  %19 = extractvalue %struct.Body %11, 2
  %20 = extractvalue %struct.Body %12, 2
  %21 = fsub double %19, %20
  %22 = call double @nbodysafe_length_squared(double %15, double %18, double %21)
  %23 = call double @llvm.sqrt.f64(double %22)
  %24 = add i32 %6, 1
  %25 = extractvalue %struct.Body %11, 6
  %26 = extractvalue %struct.Body %12, 6
  %27 = fmul double %25, %26
  %28 = fdiv double %27, %23
  %29 = fsub double %7, %28
  br label %loop.header
tailrec.else.10:
  ret double %7
}

define internal double @nbodysafe_length_squared(double %0, double %1, double %2) #0 {
entry:
  %3 = fmul double %0, %0
  %4 = fmul double %1, %1
  %5 = fadd double %3, %4
  %6 = fmul double %2, %2
  %7 = fadd double %5, %6
  ret double %7
}

define internal %struct.String @nbodysafe___instance_118_op.caret.1(%struct.String %0) #0 {
entry:
  %1 = call %struct.String @nbodysafe__anon_148(%struct.String %0)
  ret %struct.String %1
}

define internal i8* @nbodysafe___instance_119_op.caret.1(i8* %0) #0 {
entry:
  %1 = call i8* @__clone_Buffer(i8* %0)
  ret i8* %1
}

define internal i8* @nbodysafe___instance_120_op.caret.1(i8* %0) #0 {
entry:
  %1 = call i8* @__clone_Rng(i8* %0)
  ret i8* %1
}

define internal %struct.Body @nbodysafe___instance_140_op.caret.1(%struct.Body %0) #0 {
entry:
  %1 = extractvalue %struct.Body %0, 0
  %2 = extractvalue %struct.Body %0, 1
  %3 = extractvalue %struct.Body %0, 2
  %4 = extractvalue %struct.Body %0, 3
  %5 = extractvalue %struct.Body %0, 4
  %6 = extractvalue %struct.Body %0, 5
  %7 = extractvalue %struct.Body %0, 6
  %8 = call %struct.Body @nbodysafe___mk_Body(double %1, double %2, double %3, double %4, double %5, double %6, double %7)
  ret %struct.Body %8
}

define internal i32 @nbodysafe_length__instance_25(%struct.Array %0) #1 {
entry:
  %length = extractvalue %struct.Array %0, 0
  ret i32 %length
}

define internal %struct.String @nbodysafe_array_get__instance_27(%struct.Array %0, i32 %1) #1 {
entry:
  %length = extractvalue %struct.Array %0, 0
  %source = extractvalue %struct.Array %0, 1
  call void @__mml_array_check(i32 %length, i32 %1)
  %slot = getelementptr inbounds %struct.String, ptr %source, i32 %1
  %old = load %struct.String, ptr %slot
  ret %struct.String %old
}

define internal i32 @nbodysafe_length__instance_30(%struct.Array %0) #1 {
entry:
  %length = extractvalue %struct.Array %0, 0
  ret i32 %length
}

define internal %struct.Body @nbodysafe_array_get__instance_32(%struct.Array %0, i32 %1) #1 {
entry:
  %length = extractvalue %struct.Array %0, 0
  %source = extractvalue %struct.Array %0, 1
  call void @__mml_array_check(i32 %length, i32 %1)
  %slot = getelementptr inbounds %struct.Body, ptr %source, i32 %1
  %old = load %struct.Body, ptr %slot
  ret %struct.Body %old
}

define internal void @nbodysafe_array_set__instance_35(%struct.Array %0, i32 %1, %struct.Body %2) #1 {
entry:
  %length = extractvalue %struct.Array %0, 0
  %source = extractvalue %struct.Array %0, 1
  call void @__mml_array_check(i32 %length, i32 %1)
  %slot = getelementptr inbounds %struct.Body, ptr %source, i32 %1
  store %struct.Body %2, ptr %slot
  ret void
}

define internal %struct.Array @nbodysafe___array_literal_5__instance_39(%struct.Body %0, %struct.Body %1, %struct.Body %2, %struct.Body %3, %struct.Body %4) #1 {
entry:
  %data = call noalias ptr @__mml_array_allocate(i32 5, i64 56, i64 8)
  %header = insertvalue %struct.Array undef, i32 5, 0
  %array = insertvalue %struct.Array %header, ptr %data, 1
  %slot0 = getelementptr inbounds %struct.Body, ptr %data, i32 0
  store %struct.Body %0, ptr %slot0
  %slot1 = getelementptr inbounds %struct.Body, ptr %data, i32 1
  store %struct.Body %1, ptr %slot1
  %slot2 = getelementptr inbounds %struct.Body, ptr %data, i32 2
  store %struct.Body %2, ptr %slot2
  %slot3 = getelementptr inbounds %struct.Body, ptr %data, i32 3
  store %struct.Body %3, ptr %slot3
  %slot4 = getelementptr inbounds %struct.Body, ptr %data, i32 4
  store %struct.Body %4, ptr %slot4
  ret %struct.Array %array
}

define internal %struct.Array @nbodysafe___clone_Array_AN23_007300740064006c00690062003a003a0074007900700065006400650066003a003a0053007400720069006e0067(%struct.Array %0) #0 {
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
  %1 = call %struct.String @nbodysafe___instance_118_op.caret.1(%struct.String %old)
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

define internal %struct.Array @nbodysafe___clone_Array_AN27_004e0062006f006400790053006100660065003a003a0074007900700065007300740072007500630074003a003a0042006f00640079(%struct.Array %0) #0 {
entry:
  %length = extractvalue %struct.Array %0, 0
  %source = extractvalue %struct.Array %0, 1
  %data = call noalias ptr @__mml_array_allocate(i32 %length, i64 56, i64 8)
  %header = insertvalue %struct.Array undef, i32 %length, 0
  %array = insertvalue %struct.Array %header, ptr %data, 1
  %empty = icmp eq i32 %length, 0
  br i1 %empty, label %done, label %visit
visit:
  %i = phi i32 [ 0, %entry ], [ %next, %advance ]
  %slot = getelementptr inbounds %struct.Body, ptr %source, i32 %i
  %old = load %struct.Body, ptr %slot
  %1 = call %struct.Body @nbodysafe___instance_140_op.caret.1(%struct.Body %old)
  %dst = getelementptr inbounds %struct.Body, ptr %data, i32 %i
  store %struct.Body %1, ptr %dst
  br label %advance
advance:
  %next = add nuw nsw i32 %i, 1
  %more = icmp ult i32 %next, %length
  br i1 %more, label %visit, label %done
done:
  ret %struct.Array %array
}

define internal void @nbodysafe___free_Array_AN23_007300740064006c00690062003a003a0074007900700065006400650066003a003a0053007400720069006e0067(%struct.Array %0) #0 {
entry:
  %length = extractvalue %struct.Array %0, 0
  %source = extractvalue %struct.Array %0, 1
  %empty = icmp eq i32 %length, 0
  br i1 %empty, label %done, label %visit
visit:
  %i = phi i32 [ 0, %entry ], [ %next, %advance ]
  %slot = getelementptr inbounds %struct.String, ptr %source, i32 %i
  %old = load %struct.String, ptr %slot
  call void @nbodysafe__anon_147(%struct.String %old)
  br label %advance
advance:
  %next = add nuw nsw i32 %i, 1
  %more = icmp ult i32 %next, %length
  br i1 %more, label %visit, label %done
done:
  call void @mml_free_raw(ptr %source)
  ret void
}

define internal void @nbodysafe___free_Array_AN27_004e0062006f006400790053006100660065003a003a0074007900700065007300740072007500630074003a003a0042006f00640079(%struct.Array %0) #0 {
entry:
  %length = extractvalue %struct.Array %0, 0
  %source = extractvalue %struct.Array %0, 1
  call void @mml_free_raw(ptr %source)
  ret void
}

define internal void @nbodysafe___free_closure(ptr %0) #0 {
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
  %2 = call %struct.Array @nbodysafe__anon_149(i32 %0, ptr %1)
  %3 = call i32 @nbodysafe_main(%struct.Array %2)
  call void @mml_sys_flush()
  call void @nbodysafe___free_Array_AN23_007300740064006c00690062003a003a0074007900700065006400650066003a003a0053007400720069006e0067(%struct.Array %2)
  ret i32 %3
}

define internal void @nbodysafe__anon_141(i8* %0, %struct.String %1) inlinehint #0 {
entry:
  %2 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %2, align 8
  store %struct.String %1, ptr %2
  %3 = load [2 x i64], ptr %2, align 1
  call void @buffer_write(i8* %0, [2 x i64] %3)
  ret void
}
define internal void @nbodysafe__anon_142(i8* %0, %struct.String %1) inlinehint #0 {
entry:
  %2 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %2, align 8
  store %struct.String %1, ptr %2
  %3 = load [2 x i64], ptr %2, align 1
  call void @buffer_writeln(i8* %0, [2 x i64] %3)
  ret void
}
define internal %struct.String @nbodysafe__anon_143(%struct.String %0, %struct.String %1) inlinehint #0 {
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
define internal i32 @nbodysafe__anon_144(%struct.String %0) inlinehint #0 {
entry:
  %1 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %1, align 8
  store %struct.String %0, ptr %1
  %2 = load [2 x i64], ptr %1, align 1
  %3 = call i32 @str_to_int([2 x i64] %2)
  ret i32 %3
}
define internal void @nbodysafe__anon_145(%struct.String %0) inlinehint #0 {
entry:
  %1 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %1, align 8
  store %struct.String %0, ptr %1
  %2 = load [2 x i64], ptr %1, align 1
  call void @println([2 x i64] %2)
  ret void
}
define internal %struct.String @nbodysafe__anon_146(double %0, i32 %1) inlinehint #0 {
entry:
  %2 = call [2 x i64] @double_to_str_fixed(double %0, i32 %1)
  %3 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %3, align 8
  store [2 x i64] %2, ptr %3, align 1
  %4 = load %struct.String, ptr %3
  ret %struct.String %4
}
define internal void @nbodysafe__anon_147(%struct.String %0) inlinehint #0 {
entry:
  %1 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %1, align 8
  store %struct.String %0, ptr %1
  %2 = load [2 x i64], ptr %1, align 1
  call void @__free_String([2 x i64] %2)
  ret void
}
define internal %struct.String @nbodysafe__anon_148(%struct.String %0) inlinehint #0 {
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
define internal %struct.Array @nbodysafe__anon_149(i32 %0, ptr %1) inlinehint #0 {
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

define internal void @_init_globals() #0 {
  call void @_init_global_nbodysafe_pi()
  call void @_init_global_nbodysafe_solar_mass()
  call void @_init_global_nbodysafe_days_per_year()
  call void @_init_global_nbodysafe_dt()
  ret void
}

@llvm.global_ctors = appending global [1 x { i32, void ()*, i8* }] [
  { i32, void ()*, i8* } { i32 65535, void ()* @_init_globals, i8* null }
]

; TBAA Metadata
!0 = !{!"MML TBAA Root"}
!1 = !{!"Int32", !0, i64 0}
!2 = !{!"CharPtr", !0, i64 0}
!3 = !{!"String", !1, i64 0, !2, i64 8}
!4 = !{!"Double", !0, i64 0}
!5 = !{!"Body", !4, i64 0, !4, i64 8, !4, i64 16, !4, i64 24, !4, i64 32, !4, i64 40, !4, i64 48}
!6 = !{!3, !1, i64 0}
!7 = !{!3, !2, i64 8}
!8 = !{!4, !4, i64 0}
!9 = !{!5, !4, i64 0}
!10 = !{!5, !4, i64 8}
!11 = !{!5, !4, i64 16}
!12 = !{!5, !4, i64 24}
!13 = !{!5, !4, i64 32}
!14 = !{!5, !4, i64 40}
!15 = !{!5, !4, i64 48}
