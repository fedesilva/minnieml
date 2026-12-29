; ModuleID = 'EuclideanExt'
target triple = "arm64-apple-macosx"
target datalayout = "e-m:o-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-n32:64-S128-Fn32"

; Native type definitions
%struct.Array = type { i32, ptr }
%struct.String = type { i32, i8* }

; String constants
@str.0 = private constant [10 x i8] c"Checksum: ", align 1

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

define internal void @euclideanext_op.write.2(i8* %0, %struct.String %1) #0 {
entry:
  call void @euclideanext__anon_126(i8* %0, %struct.String %1)
  ret void
}

define internal void @euclideanext_op.writeln.2(i8* %0, %struct.String %1) #0 {
entry:
  call void @euclideanext__anon_127(i8* %0, %struct.String %1)
  ret void
}

define internal void @euclideanext_op.write_byte.2(i8* %0, i32 %1) #0 {
entry:
  call void @buffer_write_byte(i8* %0, i32 %1)
  ret void
}

define internal void @euclideanext_op.write_int.2(i8* %0, i32 %1) #0 {
entry:
  call void @buffer_write_int(i8* %0, i32 %1)
  ret void
}

define internal void @euclideanext_op.writeln_int.2(i8* %0, i32 %1) #0 {
entry:
  call void @buffer_writeln_int(i8* %0, i32 %1)
  ret void
}

define internal void @euclideanext_op.write_float.2(i8* %0, float %1) #0 {
entry:
  call void @buffer_write_float(i8* %0, float %1)
  ret void
}

define internal void @euclideanext_op.writeln_float.2(i8* %0, float %1) #0 {
entry:
  call void @buffer_writeln_float(i8* %0, float %1)
  ret void
}

define internal %struct.String @euclideanext_op.plus_plus.2(%struct.String %0, %struct.String %1) #0 {
entry:
  %2 = call %struct.String @euclideanext__anon_128(%struct.String %0, %struct.String %1)
  ret %struct.String %2
}

define internal i1 @euclideanext_op.and.2(i1 %0, { ptr, ptr } %1) #0 {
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

define internal i1 @euclideanext_op.or.2(i1 %0, { ptr, ptr } %1) #0 {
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

define internal %struct.String @euclideanext___mk_String(i32 %0, i8* %1) #0 {
entry:
  %2 = alloca %struct.String
  %3 = getelementptr %struct.String, %struct.String* %2, i32 0, i32 0
  store i32 %0, ptr %3, !tbaa !4
  %4 = getelementptr %struct.String, %struct.String* %2, i32 0, i32 1
  store i8* %1, ptr %4, !tbaa !5
  %5 = load %struct.String, ptr %2
  ret %struct.String %5
}

define internal i32 @euclideanext_egcd_loop(i32 %0, i32 %1, i32 %2, i32 %3) #0 {
entry:
  br label %loop.header
loop.header:
  %4 = phi i32 [ %0, %entry ], [ %5, %tailrec.else.9 ]
  %5 = phi i32 [ %1, %entry ], [ %12, %tailrec.else.9 ]
  %6 = phi i32 [ %2, %entry ], [ %7, %tailrec.else.9 ]
  %7 = phi i32 [ %3, %entry ], [ %14, %tailrec.else.9 ]
  %8 = icmp eq i32 %5, 0
  br i1 %8, label %tailrec.then.9, label %tailrec.else.9
tailrec.then.9:
  ret i32 %6
tailrec.else.9:
  %10 = call i32 @__mml_int_divide(i32 %4, i32 %5)
  %11 = mul i32 %10, %5
  %12 = sub i32 %4, %11
  %13 = mul i32 %10, %7
  %14 = sub i32 %6, %13
  br label %loop.header
}

define internal i32 @euclideanext_mod_inverse(i32 %0, i32 %1) #0 {
entry:
  %2 = call i32 @euclideanext_egcd_loop(i32 %0, i32 %1, i32 1, i32 0)
  %3 = icmp slt i32 %2, 0
  br i1 %3, label %then4, label %else5
then4:
  %7 = add i32 %2, %1
  br label %merge6
else5:
  br label %merge6
merge6:
  %8 = phi i32 [ %7, %then4 ], [ %2, %else5 ]
  ret i32 %8
}

define internal i1 @euclideanext_is_odd(i32 %0) #0 {
entry:
  %1 = call i32 @__mml_int_remainder(i32 %0, i32 2)
  %2 = icmp eq i32 %1, 1
  ret i1 %2
}

define internal i32 @euclideanext_mod_exp_loop(i32 %0, i32 %1, i32 %2, i32 %3) #0 {
entry:
  br label %loop.header
loop.header:
  %4 = phi i32 [ %0, %entry ], [ %18, %merge13 ]
  %5 = phi i32 [ %1, %entry ], [ %19, %merge13 ]
  %6 = phi i32 [ %2, %entry ], [ %6, %merge13 ]
  %7 = phi i32 [ %3, %entry ], [ %16, %merge13 ]
  %8 = icmp eq i32 %5, 0
  br i1 %8, label %tailrec.then.9, label %tailrec.else.9
tailrec.then.9:
  ret i32 %7
tailrec.else.9:
  %10 = call i1 @euclideanext_is_odd(i32 %5)
  br i1 %10, label %then11, label %else12
then11:
  %14 = mul i32 %7, %4
  %15 = call i32 @__mml_int_remainder(i32 %14, i32 %6)
  br label %merge13
else12:
  br label %merge13
merge13:
  %16 = phi i32 [ %15, %then11 ], [ %7, %else12 ]
  %17 = mul i32 %4, %4
  %18 = call i32 @__mml_int_remainder(i32 %17, i32 %6)
  %19 = call i32 @__mml_int_divide(i32 %5, i32 2)
  br label %loop.header
}

define internal i32 @euclideanext_mod_exp(i32 %0, i32 %1, i32 %2) #0 {
entry:
  %3 = call i32 @euclideanext_mod_exp_loop(i32 %0, i32 %1, i32 %2, i32 1)
  ret i32 %3
}

define internal i32 @euclideanext_rsa_bench_loop(i32 %0, i32 %1, i32 %2, i32 %3) #0 {
entry:
  br label %loop.header
loop.header:
  %4 = phi i32 [ %0, %entry ], [ %12, %tailrec.else.9 ]
  %5 = phi i32 [ %1, %entry ], [ %5, %tailrec.else.9 ]
  %6 = phi i32 [ %2, %entry ], [ %6, %tailrec.else.9 ]
  %7 = phi i32 [ %3, %entry ], [ %13, %tailrec.else.9 ]
  %8 = icmp sge i32 %4, %5
  br i1 %8, label %tailrec.then.9, label %tailrec.else.9
tailrec.then.9:
  ret i32 %7
tailrec.else.9:
  %10 = call i32 @euclideanext_mod_exp(i32 %4, i32 65537, i32 %6)
  %11 = call i32 @euclideanext_mod_inverse(i32 %10, i32 %6)
  %12 = add i32 %4, 1
  %13 = add i32 %7, %11
  br label %loop.header
}

define void @euclideanext_main() #0 {
entry:
  %0 = call i32 @euclideanext_rsa_bench_loop(i32 2, i32 10000, i32 10007, i32 0)
  %1 = getelementptr [10 x i8], [10 x i8]* @str.0, i64 0, i64 0
  %2 = insertvalue %struct.String undef, i32 10, 0
  %3 = insertvalue %struct.String %2, ptr %1, 1
  %4 = call %struct.String @euclideanext__anon_129(i32 %0)
  %5 = call %struct.String @euclideanext_op.plus_plus.2(%struct.String %3, %struct.String %4)
  call void @euclideanext__anon_130(%struct.String %4)
  call void @euclideanext__anon_131(%struct.String %5)
  call void @euclideanext__anon_130(%struct.String %5)
  ret void
}

define internal %struct.String @euclideanext___instance_108_op.caret.1(%struct.String %0) #0 {
entry:
  %1 = call %struct.String @euclideanext__anon_132(%struct.String %0)
  ret %struct.String %1
}

define internal i8* @euclideanext___instance_109_op.caret.1(i8* %0) #0 {
entry:
  %1 = call i8* @__clone_Buffer(i8* %0)
  ret i8* %1
}

define internal i8* @euclideanext___instance_110_op.caret.1(i8* %0) #0 {
entry:
  %1 = call i8* @__clone_Rng(i8* %0)
  ret i8* %1
}

define internal void @euclideanext___free_closure(ptr %0) #0 {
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
  call void @euclideanext_main()
  call void @mml_sys_flush()
  ret i32 0
}

define internal void @euclideanext__anon_126(i8* %0, %struct.String %1) inlinehint #0 {
entry:
  %2 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %2, align 8
  store %struct.String %1, ptr %2
  %3 = load [2 x i64], ptr %2, align 1
  call void @buffer_write(i8* %0, [2 x i64] %3)
  ret void
}
define internal void @euclideanext__anon_127(i8* %0, %struct.String %1) inlinehint #0 {
entry:
  %2 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %2, align 8
  store %struct.String %1, ptr %2
  %3 = load [2 x i64], ptr %2, align 1
  call void @buffer_writeln(i8* %0, [2 x i64] %3)
  ret void
}
define internal %struct.String @euclideanext__anon_128(%struct.String %0, %struct.String %1) inlinehint #0 {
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
define internal %struct.String @euclideanext__anon_129(i32 %0) inlinehint #0 {
entry:
  %1 = call [2 x i64] @int_to_str(i32 %0)
  %2 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %2, align 8
  store [2 x i64] %1, ptr %2, align 1
  %3 = load %struct.String, ptr %2
  ret %struct.String %3
}
define internal void @euclideanext__anon_130(%struct.String %0) inlinehint #0 {
entry:
  %1 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %1, align 8
  store %struct.String %0, ptr %1
  %2 = load [2 x i64], ptr %1, align 1
  call void @__free_String([2 x i64] %2)
  ret void
}
define internal void @euclideanext__anon_131(%struct.String %0) inlinehint #0 {
entry:
  %1 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %1, align 8
  store %struct.String %0, ptr %1
  %2 = load [2 x i64], ptr %1, align 1
  call void @println([2 x i64] %2)
  ret void
}
define internal %struct.String @euclideanext__anon_132(%struct.String %0) inlinehint #0 {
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

attributes #0 = { "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #1 = { inlinehint "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }

; TBAA Metadata
!0 = !{!"MML TBAA Root"}
!1 = !{!"Int32", !0, i64 0}
!2 = !{!"CharPtr", !0, i64 0}
!3 = !{!"String", !1, i64 0, !2, i64 8}
!4 = !{!3, !1, i64 0}
!5 = !{!3, !2, i64 8}
