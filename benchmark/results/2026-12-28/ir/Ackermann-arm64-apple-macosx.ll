; ModuleID = 'Ackermann'
target triple = "arm64-apple-macosx"
target datalayout = "e-m:o-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-n32:64-S128-Fn32"

; Native type definitions
%struct.Array = type { i32, ptr }
%struct.String = type { i32, i8* }

; String constants
@str.0 = private constant [19 x i8] c"ackermann(3, 10) = ", align 1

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

define internal void @ackermann_op.write.2(i8* %0, %struct.String %1) #0 {
entry:
  call void @ackermann__anon_121(i8* %0, %struct.String %1)
  ret void
}

define internal void @ackermann_op.writeln.2(i8* %0, %struct.String %1) #0 {
entry:
  call void @ackermann__anon_122(i8* %0, %struct.String %1)
  ret void
}

define internal void @ackermann_op.write_byte.2(i8* %0, i32 %1) #0 {
entry:
  call void @buffer_write_byte(i8* %0, i32 %1)
  ret void
}

define internal void @ackermann_op.write_int.2(i8* %0, i32 %1) #0 {
entry:
  call void @buffer_write_int(i8* %0, i32 %1)
  ret void
}

define internal void @ackermann_op.writeln_int.2(i8* %0, i32 %1) #0 {
entry:
  call void @buffer_writeln_int(i8* %0, i32 %1)
  ret void
}

define internal void @ackermann_op.write_float.2(i8* %0, float %1) #0 {
entry:
  call void @buffer_write_float(i8* %0, float %1)
  ret void
}

define internal void @ackermann_op.writeln_float.2(i8* %0, float %1) #0 {
entry:
  call void @buffer_writeln_float(i8* %0, float %1)
  ret void
}

define internal %struct.String @ackermann_op.plus_plus.2(%struct.String %0, %struct.String %1) #0 {
entry:
  %2 = call %struct.String @ackermann__anon_123(%struct.String %0, %struct.String %1)
  ret %struct.String %2
}

define internal i1 @ackermann_op.and.2(i1 %0, { ptr, ptr } %1) #0 {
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

define internal i1 @ackermann_op.or.2(i1 %0, { ptr, ptr } %1) #0 {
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

define internal %struct.String @ackermann___mk_String(i32 %0, i8* %1) #0 {
entry:
  %2 = alloca %struct.String
  %3 = getelementptr %struct.String, %struct.String* %2, i32 0, i32 0
  store i32 %0, ptr %3, !tbaa !4
  %4 = getelementptr %struct.String, %struct.String* %2, i32 0, i32 1
  store i8* %1, ptr %4, !tbaa !5
  %5 = load %struct.String, ptr %2
  ret %struct.String %5
}

define internal i32 @ackermann_ackermann(i32 %0, i32 %1) #0 {
entry:
  br label %loop.header
loop.header:
  %2 = phi i32 [ %0, %entry ], [ %9, %tailrec.then.8 ], [ %10, %tailrec.else.8 ]
  %3 = phi i32 [ %1, %entry ], [ 1, %tailrec.then.8 ], [ %12, %tailrec.else.8 ]
  %4 = icmp eq i32 %2, 0
  br i1 %4, label %tailrec.then.5, label %tailrec.else.5
tailrec.then.5:
  %6 = add i32 %3, 1
  ret i32 %6
tailrec.else.5:
  %7 = icmp eq i32 %3, 0
  br i1 %7, label %tailrec.then.8, label %tailrec.else.8
tailrec.then.8:
  %9 = sub i32 %2, 1
  br label %loop.header
tailrec.else.8:
  %10 = sub i32 %2, 1
  %11 = sub i32 %3, 1
  %12 = call i32 @ackermann_ackermann(i32 %2, i32 %11)
  br label %loop.header
}

define void @ackermann_main() #0 {
entry:
  %0 = call i32 @ackermann_ackermann(i32 3, i32 10)
  %1 = getelementptr [19 x i8], [19 x i8]* @str.0, i64 0, i64 0
  %2 = insertvalue %struct.String undef, i32 19, 0
  %3 = insertvalue %struct.String %2, ptr %1, 1
  %4 = call %struct.String @ackermann__anon_124(i32 %0)
  %5 = call %struct.String @ackermann_op.plus_plus.2(%struct.String %3, %struct.String %4)
  call void @ackermann__anon_125(%struct.String %4)
  call void @ackermann__anon_126(%struct.String %5)
  call void @ackermann__anon_125(%struct.String %5)
  ret void
}

define internal %struct.String @ackermann___instance_103_op.caret.1(%struct.String %0) #0 {
entry:
  %1 = call %struct.String @ackermann__anon_127(%struct.String %0)
  ret %struct.String %1
}

define internal i8* @ackermann___instance_104_op.caret.1(i8* %0) #0 {
entry:
  %1 = call i8* @__clone_Buffer(i8* %0)
  ret i8* %1
}

define internal i8* @ackermann___instance_105_op.caret.1(i8* %0) #0 {
entry:
  %1 = call i8* @__clone_Rng(i8* %0)
  ret i8* %1
}

define internal void @ackermann___free_closure(ptr %0) #0 {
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
  call void @ackermann_main()
  call void @mml_sys_flush()
  ret i32 0
}

define internal void @ackermann__anon_121(i8* %0, %struct.String %1) inlinehint #0 {
entry:
  %2 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %2, align 8
  store %struct.String %1, ptr %2
  %3 = load [2 x i64], ptr %2, align 1
  call void @buffer_write(i8* %0, [2 x i64] %3)
  ret void
}
define internal void @ackermann__anon_122(i8* %0, %struct.String %1) inlinehint #0 {
entry:
  %2 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %2, align 8
  store %struct.String %1, ptr %2
  %3 = load [2 x i64], ptr %2, align 1
  call void @buffer_writeln(i8* %0, [2 x i64] %3)
  ret void
}
define internal %struct.String @ackermann__anon_123(%struct.String %0, %struct.String %1) inlinehint #0 {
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
define internal %struct.String @ackermann__anon_124(i32 %0) inlinehint #0 {
entry:
  %1 = call [2 x i64] @int_to_str(i32 %0)
  %2 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %2, align 8
  store [2 x i64] %1, ptr %2, align 1
  %3 = load %struct.String, ptr %2
  ret %struct.String %3
}
define internal void @ackermann__anon_125(%struct.String %0) inlinehint #0 {
entry:
  %1 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %1, align 8
  store %struct.String %0, ptr %1
  %2 = load [2 x i64], ptr %1, align 1
  call void @__free_String([2 x i64] %2)
  ret void
}
define internal void @ackermann__anon_126(%struct.String %0) inlinehint #0 {
entry:
  %1 = alloca [16 x i8], align 8
  store [16 x i8] zeroinitializer, ptr %1, align 8
  store %struct.String %0, ptr %1
  %2 = load [2 x i64], ptr %1, align 1
  call void @println([2 x i64] %2)
  ret void
}
define internal %struct.String @ackermann__anon_127(%struct.String %0) inlinehint #0 {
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
