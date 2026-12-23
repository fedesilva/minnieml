; ModuleID = 'Sieve_opt.bc'
source_filename = "llvm-link"
target datalayout = "e-m:o-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-n32:64-S128-Fn32"
target triple = "arm64-apple-macosx26.0.0"

%struct.StringArray = type { i32, ptr }

@str.0 = private constant [43 x i8] c"Usage: sieve [limit between 2 and 10000000]", align 1
@str.1 = private unnamed_addr constant [14 x i8] c"Primes found: ", align 1
@.str.1 = private unnamed_addr constant [2 x i8] c"\0A\00", align 1
@.str.12 = private unnamed_addr constant [25 x i8] c"str_to_int: empty string\00", align 1
@.str.13 = private unnamed_addr constant [33 x i8] c"str_to_int: no digits after sign\00", align 1
@.str.14 = private unnamed_addr constant [32 x i8] c"str_to_int: non-digit character\00", align 1
@.str.15 = private unnamed_addr constant [33 x i8] c"str_to_int: integer out of range\00", align 1
@__stderrp = external local_unnamed_addr global ptr, align 8
@.str.18 = private unnamed_addr constant [54 x i8] c"StringArray index out of bounds: %lld (length: %lld)\0A\00", align 1
@.str.22 = private unnamed_addr constant [8 x i8] c"panic: \00", align 1
@.str.23 = private unnamed_addr constant [14 x i8] c"out of memory\00", align 1
@stdout_buffer = internal unnamed_addr global ptr null, align 8
@.str.24 = private unnamed_addr constant [27 x i8] c"length exceeds Int32 range\00", align 1

; Function Attrs: nounwind
define internal range(i32 0, 2) i32 @sieve_main(%struct.StringArray %0) local_unnamed_addr #0 {
entry:
  %.fca.0.extract.i = extractvalue %struct.StringArray %0, 0
  %1 = icmp sgt i32 %.fca.0.extract.i, 0
  br i1 %1, label %then3, label %merge5

then3:                                            ; preds = %entry
  %.fca.1.extract7.i = extractvalue %struct.StringArray %0, 1
  %.not = icmp eq ptr %.fca.1.extract7.i, null
  br i1 %.not, label %2, label %sieve__anon_147.exit

2:                                                ; preds = %then3
  %3 = load ptr, ptr @__stderrp, align 8, !tbaa !10
  %4 = zext nneg i32 %.fca.0.extract.i to i64
  %5 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %3, ptr noundef nonnull @.str.18, i64 noundef 0, i64 noundef %4) #13
  %6 = load ptr, ptr @__stderrp, align 8, !tbaa !10
  %7 = tail call i32 @fflush(ptr noundef %6)
  tail call void @exit(i32 noundef 1) #14
  unreachable

sieve__anon_147.exit:                             ; preds = %then3
  %8 = load i64, ptr %.fca.1.extract7.i, align 8
  %9 = getelementptr inbounds nuw i8, ptr %.fca.1.extract7.i, i64 8
  %10 = load i64, ptr %9, align 8, !tbaa !13
  %.sroa.0.0.insert.ext.i = and i64 %8, 4294967295
  %.fca.0.insert.i2 = insertvalue [2 x i64] poison, i64 %.sroa.0.0.insert.ext.i, 0
  %.fca.1.insert.i3 = insertvalue [2 x i64] %.fca.0.insert.i2, i64 %10, 1
  %11 = tail call i32 @str_to_int([2 x i64] %.fca.1.insert.i3)
  br label %merge5

merge5:                                           ; preds = %entry, %sieve__anon_147.exit
  %12 = phi i32 [ %11, %sieve__anon_147.exit ], [ 10000000, %entry ]
  %13 = icmp sgt i32 %.fca.0.extract.i, 1
  %14 = add i32 %12, -10000001
  %15 = icmp ult i32 %14, -9999999
  %16 = or i1 %13, %15
  br i1 %16, label %then14, label %else15

then14:                                           ; preds = %merge5
  tail call void @println([2 x i64] [i64 43, i64 ptrtoint (ptr @str.0 to i64)])
  br label %merge16

else15:                                           ; preds = %merge5
  %17 = add nuw nsw i32 %12, 1
  %18 = lshr i32 %17, 1
  %19 = shl nuw nsw i32 %18, 2
  %20 = zext nneg i32 %19 to i64
  %21 = tail call ptr @malloc(i64 noundef %20) #15
  %22 = icmp eq ptr %21, null
  br i1 %22, label %23, label %sieve__anon_144.exit.i

23:                                               ; preds = %else15
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.23)
  unreachable

sieve__anon_144.exit.i:                           ; preds = %else15
  %24 = zext nneg i32 %18 to i64
  tail call void @llvm.experimental.memset.pattern.p0.i32.i64(ptr nonnull align 4 %21, i32 1, i64 %24, i1 false), !tbaa !15
  store i32 0, ptr %21, align 4, !tbaa !15
  %25 = lshr i32 %12, 1
  br label %loop.header.i.i

loop.header.i.i:                                  ; preds = %loop.header.i.i, %sieve__anon_144.exit.i
  %26 = phi i32 [ %25, %sieve__anon_144.exit.i ], [ %29, %loop.header.i.i ]
  %27 = sdiv i32 %12, %26
  %28 = add nsw i32 %27, %26
  %29 = sdiv i32 %28, 2
  %30 = icmp slt i32 %29, %26
  br i1 %30, label %loop.header.i.i, label %sieve_isqrt.exit.i

sieve_isqrt.exit.i:                               ; preds = %loop.header.i.i
  %.not11.i.i = icmp slt i32 %26, 3
  br i1 %.not11.i.i, label %iter.check, label %tailrec.then.9.lr.ph.i.i

tailrec.then.9.lr.ph.i.i:                         ; preds = %sieve_isqrt.exit.i
  %31 = lshr i32 %26, 1
  %32 = add nuw nsw i32 %31, 1
  br label %tailrec.then.9.i.i

tailrec.then.9.i.i:                               ; preds = %sieve_clear_multiples.exit.i.i, %tailrec.then.9.lr.ph.i.i
  %33 = phi i32 [ 3, %tailrec.then.9.lr.ph.i.i ], [ %50, %sieve_clear_multiples.exit.i.i ]
  %34 = sdiv i32 %33, 2
  %35 = icmp sgt i32 %34, %31
  br i1 %35, label %iter.check, label %tailrec.else.7.preheader.i.i.i

tailrec.else.7.preheader.i.i.i:                   ; preds = %tailrec.then.9.i.i
  %36 = sext i32 %34 to i64
  br label %tailrec.else.7.i.i.i

tailrec.else.7.i.i.i:                             ; preds = %tailrec.else.10.i.i.i, %tailrec.else.7.preheader.i.i.i
  %indvars.iv.i.i.i = phi i64 [ %36, %tailrec.else.7.preheader.i.i.i ], [ %indvars.iv.next.i.i.i, %tailrec.else.10.i.i.i ]
  %37 = getelementptr inbounds [4 x i8], ptr %21, i64 %indvars.iv.i.i.i
  %38 = load i32, ptr %37, align 4, !tbaa !15
  %39 = icmp eq i32 %38, 1
  br i1 %39, label %sieve_find_next_prime.exit.i.i, label %tailrec.else.10.i.i.i

tailrec.else.10.i.i.i:                            ; preds = %tailrec.else.7.i.i.i
  %indvars.iv.next.i.i.i = add nsw i64 %indvars.iv.i.i.i, 1
  %lftr.wideiv.i.i.i = trunc i64 %indvars.iv.next.i.i.i to i32
  %exitcond.not.i.i.i = icmp eq i32 %32, %lftr.wideiv.i.i.i
  br i1 %exitcond.not.i.i.i, label %iter.check, label %tailrec.else.7.i.i.i

sieve_find_next_prime.exit.i.i:                   ; preds = %tailrec.else.7.i.i.i
  %.not3.i.i = icmp eq i64 %indvars.iv.i.i.i, 0
  br i1 %.not3.i.i, label %iter.check, label %tailrec.then.14.i.i

tailrec.then.14.i.i:                              ; preds = %sieve_find_next_prime.exit.i.i
  %40 = trunc nsw i64 %indvars.iv.i.i.i to i32
  %41 = shl nsw i32 %40, 1
  %42 = or disjoint i32 %41, 1
  %43 = mul nsw i32 %42, %42
  %44 = lshr i32 %43, 1
  %45 = icmp samesign ult i32 %44, %18
  br i1 %45, label %tailrec.then.9.lr.ph.i.i.i, label %sieve_clear_multiples.exit.i.i

tailrec.then.9.lr.ph.i.i.i:                       ; preds = %tailrec.then.14.i.i
  %46 = zext nneg i32 %44 to i64
  %47 = sext i32 %42 to i64
  br label %tailrec.then.9.i.i.i

tailrec.then.9.i.i.i:                             ; preds = %tailrec.then.9.i.i.i, %tailrec.then.9.lr.ph.i.i.i
  %indvars.iv.i5.i.i = phi i64 [ %46, %tailrec.then.9.lr.ph.i.i.i ], [ %indvars.iv.next.i6.i.i, %tailrec.then.9.i.i.i ]
  %48 = getelementptr inbounds [4 x i8], ptr %21, i64 %indvars.iv.i5.i.i
  store i32 0, ptr %48, align 4, !tbaa !15
  %indvars.iv.next.i6.i.i = add nsw i64 %indvars.iv.i5.i.i, %47
  %49 = icmp slt i64 %indvars.iv.next.i6.i.i, %24
  br i1 %49, label %tailrec.then.9.i.i.i, label %sieve_clear_multiples.exit.i.i

sieve_clear_multiples.exit.i.i:                   ; preds = %tailrec.then.9.i.i.i, %tailrec.then.14.i.i
  %50 = add nsw i32 %41, 3
  %.not.i.i = icmp sgt i32 %50, %26
  br i1 %.not.i.i, label %iter.check, label %tailrec.then.9.i.i

iter.check:                                       ; preds = %sieve_clear_multiples.exit.i.i, %sieve_find_next_prime.exit.i.i, %tailrec.then.9.i.i, %tailrec.else.10.i.i.i, %sieve_isqrt.exit.i
  %min.iters.check = icmp ult i32 %12, 7
  br i1 %min.iters.check, label %tailrec.then.9.i.i1.i.preheader, label %vector.main.loop.iter.check

vector.main.loop.iter.check:                      ; preds = %iter.check
  %min.iters.check40 = icmp ult i32 %12, 31
  br i1 %min.iters.check40, label %vec.epilog.ph, label %vector.ph

vector.ph:                                        ; preds = %vector.main.loop.iter.check
  %n.mod.vf = and i64 %24, 12
  %n.vec = and i64 %24, 16777200
  br label %vector.body

vector.body:                                      ; preds = %vector.body, %vector.ph
  %index = phi i64 [ 0, %vector.ph ], [ %index.next, %vector.body ]
  %vec.phi = phi <4 x i32> [ <i32 1, i32 0, i32 0, i32 0>, %vector.ph ], [ %55, %vector.body ]
  %vec.phi41 = phi <4 x i32> [ zeroinitializer, %vector.ph ], [ %56, %vector.body ]
  %vec.phi42 = phi <4 x i32> [ zeroinitializer, %vector.ph ], [ %57, %vector.body ]
  %vec.phi43 = phi <4 x i32> [ zeroinitializer, %vector.ph ], [ %58, %vector.body ]
  %51 = getelementptr inbounds nuw [4 x i8], ptr %21, i64 %index
  %52 = getelementptr inbounds nuw i8, ptr %51, i64 16
  %53 = getelementptr inbounds nuw i8, ptr %51, i64 32
  %54 = getelementptr inbounds nuw i8, ptr %51, i64 48
  %wide.load = load <4 x i32>, ptr %51, align 4, !tbaa !15
  %wide.load44 = load <4 x i32>, ptr %52, align 4, !tbaa !15
  %wide.load45 = load <4 x i32>, ptr %53, align 4, !tbaa !15
  %wide.load46 = load <4 x i32>, ptr %54, align 4, !tbaa !15
  %55 = add <4 x i32> %wide.load, %vec.phi
  %56 = add <4 x i32> %wide.load44, %vec.phi41
  %57 = add <4 x i32> %wide.load45, %vec.phi42
  %58 = add <4 x i32> %wide.load46, %vec.phi43
  %index.next = add nuw i64 %index, 16
  %59 = icmp eq i64 %index.next, %n.vec
  br i1 %59, label %middle.block, label %vector.body, !llvm.loop !16

middle.block:                                     ; preds = %vector.body
  %bin.rdx = add <4 x i32> %56, %55
  %bin.rdx47 = add <4 x i32> %57, %bin.rdx
  %bin.rdx48 = add <4 x i32> %58, %bin.rdx47
  %60 = tail call i32 @llvm.vector.reduce.add.v4i32(<4 x i32> %bin.rdx48)
  %cmp.n = icmp eq i64 %n.vec, %24
  br i1 %cmp.n, label %sieve_run_sieve.exit, label %vec.epilog.iter.check

vec.epilog.iter.check:                            ; preds = %middle.block
  %min.epilog.iters.check = icmp eq i64 %n.mod.vf, 0
  br i1 %min.epilog.iters.check, label %tailrec.then.9.i.i1.i.preheader, label %vec.epilog.ph, !prof !19

vec.epilog.ph:                                    ; preds = %vector.main.loop.iter.check, %vec.epilog.iter.check
  %vec.epilog.resume.val = phi i64 [ %n.vec, %vec.epilog.iter.check ], [ 0, %vector.main.loop.iter.check ]
  %bc.merge.rdx = phi i32 [ %60, %vec.epilog.iter.check ], [ 1, %vector.main.loop.iter.check ]
  %n.vec50 = and i64 %24, 16777212
  %61 = insertelement <4 x i32> <i32 poison, i32 0, i32 0, i32 0>, i32 %bc.merge.rdx, i64 0
  br label %vec.epilog.vector.body

vec.epilog.vector.body:                           ; preds = %vec.epilog.vector.body, %vec.epilog.ph
  %index51 = phi i64 [ %vec.epilog.resume.val, %vec.epilog.ph ], [ %index.next54, %vec.epilog.vector.body ]
  %vec.phi52 = phi <4 x i32> [ %61, %vec.epilog.ph ], [ %63, %vec.epilog.vector.body ]
  %62 = getelementptr inbounds nuw [4 x i8], ptr %21, i64 %index51
  %wide.load53 = load <4 x i32>, ptr %62, align 4, !tbaa !15
  %63 = add <4 x i32> %wide.load53, %vec.phi52
  %index.next54 = add nuw i64 %index51, 4
  %64 = icmp eq i64 %index.next54, %n.vec50
  br i1 %64, label %vec.epilog.middle.block, label %vec.epilog.vector.body, !llvm.loop !20

vec.epilog.middle.block:                          ; preds = %vec.epilog.vector.body
  %65 = tail call i32 @llvm.vector.reduce.add.v4i32(<4 x i32> %63)
  %cmp.n55 = icmp eq i64 %n.vec50, %24
  br i1 %cmp.n55, label %sieve_run_sieve.exit, label %tailrec.then.9.i.i1.i.preheader

tailrec.then.9.i.i1.i.preheader:                  ; preds = %iter.check, %vec.epilog.iter.check, %vec.epilog.middle.block
  %indvars.iv.i.i2.i.ph = phi i64 [ 0, %iter.check ], [ %n.vec, %vec.epilog.iter.check ], [ %n.vec50, %vec.epilog.middle.block ]
  %.ph = phi i32 [ 1, %iter.check ], [ %60, %vec.epilog.iter.check ], [ %65, %vec.epilog.middle.block ]
  br label %tailrec.then.9.i.i1.i

tailrec.then.9.i.i1.i:                            ; preds = %tailrec.then.9.i.i1.i.preheader, %tailrec.then.9.i.i1.i
  %indvars.iv.i.i2.i = phi i64 [ %indvars.iv.next.i.i3.i, %tailrec.then.9.i.i1.i ], [ %indvars.iv.i.i2.i.ph, %tailrec.then.9.i.i1.i.preheader ]
  %66 = phi i32 [ %69, %tailrec.then.9.i.i1.i ], [ %.ph, %tailrec.then.9.i.i1.i.preheader ]
  %67 = getelementptr inbounds nuw [4 x i8], ptr %21, i64 %indvars.iv.i.i2.i
  %68 = load i32, ptr %67, align 4, !tbaa !15
  %indvars.iv.next.i.i3.i = add nuw nsw i64 %indvars.iv.i.i2.i, 1
  %69 = add nsw i32 %68, %66
  %exitcond.not.i.i4.i = icmp eq i64 %indvars.iv.next.i.i3.i, %24
  br i1 %exitcond.not.i.i4.i, label %sieve_run_sieve.exit, label %tailrec.then.9.i.i1.i, !llvm.loop !21

sieve_run_sieve.exit:                             ; preds = %tailrec.then.9.i.i1.i, %vec.epilog.middle.block, %middle.block
  %.lcssa = phi i32 [ %65, %vec.epilog.middle.block ], [ %60, %middle.block ], [ %69, %tailrec.then.9.i.i1.i ]
  tail call void @free(ptr noundef nonnull %21)
  %70 = tail call [2 x i64] @int_to_str(i32 %.lcssa)
  %.fca.1.extract.i = extractvalue [2 x i64] %70, 1
  %71 = inttoptr i64 %.fca.1.extract.i to ptr
  %.not.i.i8 = icmp eq i64 %.fca.1.extract.i, 0
  br i1 %.not.i.i8, label %72, label %77

72:                                               ; preds = %sieve_run_sieve.exit
  %73 = tail call dereferenceable_or_null(15) ptr @malloc(i64 noundef 15) #15
  %74 = icmp eq ptr %73, null
  br i1 %74, label %75, label %sieve_op.plus_plus.2.exit.thread

75:                                               ; preds = %72
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.23)
  unreachable

sieve_op.plus_plus.2.exit.thread:                 ; preds = %72
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 dereferenceable(14) %73, ptr noundef nonnull align 1 dereferenceable(14) @str.1, i64 noundef 14, i1 noundef false) #13
  %76 = getelementptr inbounds nuw i8, ptr %73, i64 14
  store i8 0, ptr %76, align 1, !tbaa !22
  br label %sieve__anon_151.exit

77:                                               ; preds = %sieve_run_sieve.exit
  %.fca.0.extract.i4 = extractvalue [2 x i64] %70, 0
  %sext = shl i64 %.fca.0.extract.i4, 32
  %78 = ashr exact i64 %sext, 32
  %79 = add nsw i64 %78, 14
  %80 = icmp ugt i64 %79, 2147483647
  br i1 %80, label %81, label %82

81:                                               ; preds = %77
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.24)
  unreachable

82:                                               ; preds = %77
  %83 = add nsw i64 %78, 15
  %84 = tail call ptr @malloc(i64 noundef %83) #15
  %85 = icmp eq ptr %84, null
  br i1 %85, label %86, label %87

86:                                               ; preds = %82
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.23)
  unreachable

87:                                               ; preds = %82
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 dereferenceable(14) %84, ptr noundef nonnull align 1 dereferenceable(14) @str.1, i64 noundef 14, i1 noundef false) #13
  %88 = getelementptr inbounds nuw i8, ptr %84, i64 14
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %88, ptr noundef nonnull align 1 %71, i64 noundef %78, i1 noundef false) #13
  %89 = getelementptr inbounds nuw i8, ptr %84, i64 %79
  store i8 0, ptr %89, align 1, !tbaa !22
  tail call void @free(ptr noundef nonnull %71)
  br label %sieve__anon_151.exit

sieve__anon_151.exit:                             ; preds = %sieve_op.plus_plus.2.exit.thread, %87
  %.in.i.i20 = phi ptr [ %73, %sieve_op.plus_plus.2.exit.thread ], [ %84, %87 ]
  %.sroa.0.sroa.0.0.extract.trunc.i.i19 = phi i64 [ 14, %sieve_op.plus_plus.2.exit.thread ], [ %79, %87 ]
  %90 = ptrtoint ptr %.in.i.i20 to i64
  %.fca.0.insert.i13 = insertvalue [2 x i64] poison, i64 %.sroa.0.sroa.0.0.extract.trunc.i.i19, 0
  %.fca.1.insert.i14 = insertvalue [2 x i64] %.fca.0.insert.i13, i64 %90, 1
  tail call void @println([2 x i64] %.fca.1.insert.i14)
  tail call void @free(ptr noundef nonnull %.in.i.i20)
  br label %merge16

merge16:                                          ; preds = %sieve__anon_151.exit, %then14
  %91 = phi i32 [ 1, %then14 ], [ 0, %sieve__anon_151.exit ]
  ret i32 %91
}

; Function Attrs: nounwind
define range(i32 0, 2) i32 @main(i32 %0, ptr nofree readonly captures(none) %1) local_unnamed_addr #0 {
entry:
  %2 = tail call [2 x i64] @mml_args_to_array(i32 %0, ptr readonly %1)
  %.fca.0.extract.i = extractvalue [2 x i64] %2, 0
  %.sroa.0.sroa.0.0.extract.trunc.i = trunc i64 %.fca.0.extract.i to i32
  %.fca.1.extract.i = extractvalue [2 x i64] %2, 1
  %.fca.0.insert.i = insertvalue %struct.StringArray poison, i32 %.sroa.0.sroa.0.0.extract.trunc.i, 0
  %3 = inttoptr i64 %.fca.1.extract.i to ptr
  %.fca.1.insert.i = insertvalue %struct.StringArray %.fca.0.insert.i, ptr %3, 1
  %4 = tail call i32 @sieve_main(%struct.StringArray %.fca.1.insert.i)
  tail call void @mml_sys_flush()
  %.sroa.0.0.insert.ext.i = and i64 %.fca.0.extract.i, 4294967295
  %5 = icmp eq i64 %.fca.1.extract.i, 0
  br i1 %5, label %sieve__anon_157.exit, label %6

6:                                                ; preds = %entry
  %7 = icmp sgt i32 %.sroa.0.sroa.0.0.extract.trunc.i, 0
  br i1 %7, label %.preheader.i, label %.loopexit.i.i

.loopexit.i.i:                                    ; preds = %15, %6
  tail call void @free(ptr noundef nonnull %3)
  br label %sieve__anon_157.exit

.preheader.i:                                     ; preds = %6, %15
  %8 = phi i64 [ %16, %15 ], [ 0, %6 ]
  %9 = getelementptr inbounds nuw [16 x i8], ptr %3, i64 %8
  %10 = getelementptr inbounds nuw i8, ptr %9, i64 8
  %11 = load i64, ptr %10, align 8
  %12 = icmp eq i64 %11, 0
  br i1 %12, label %15, label %13

13:                                               ; preds = %.preheader.i
  %14 = inttoptr i64 %11 to ptr
  tail call void @free(ptr noundef %14)
  br label %15

15:                                               ; preds = %13, %.preheader.i
  %16 = add nuw nsw i64 %8, 1
  %17 = icmp eq i64 %16, %.sroa.0.0.insert.ext.i
  br i1 %17, label %.loopexit.i.i, label %.preheader.i, !llvm.loop !23

sieve__anon_157.exit:                             ; preds = %entry, %.loopexit.i.i
  ret i32 %4
}

; Function Attrs: mustprogress nofree nounwind willreturn allockind("alloc,uninitialized") allocsize(0) memory(inaccessiblemem: readwrite, errnomem: write)
declare noalias noundef ptr @malloc(i64 noundef) local_unnamed_addr #1

; Function Attrs: cold noreturn nounwind ssp uwtable(sync)
define internal fastcc void @mml_panic(ptr noundef %0) unnamed_addr #2 {
  %2 = tail call i64 @"\01_write"(i32 noundef 2, ptr noundef nonnull @.str.22, i64 noundef 7) #13
  %3 = tail call i64 @strlen(ptr noundef nonnull dereferenceable(1) %0) #13
  %4 = tail call i64 @"\01_write"(i32 noundef 2, ptr noundef nonnull %0, i64 noundef %3) #13
  %5 = tail call i64 @"\01_write"(i32 noundef 2, ptr noundef nonnull @.str.1, i64 noundef 1) #13
  tail call void @abort() #14
  unreachable
}

declare i64 @"\01_write"(i32 noundef, ptr noundef, i64 noundef) local_unnamed_addr #3

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: read)
declare i64 @strlen(ptr noundef captures(none)) local_unnamed_addr #4

; Function Attrs: cold nofree noreturn nounwind
declare void @abort() local_unnamed_addr #5

; Function Attrs: nounwind ssp uwtable(sync)
define internal void @mml_sys_flush() local_unnamed_addr #6 {
  %1 = load ptr, ptr @stdout_buffer, align 8, !tbaa !25
  %2 = icmp eq ptr %1, null
  br i1 %2, label %3, label %14

3:                                                ; preds = %0
  %4 = tail call dereferenceable_or_null(32) ptr @malloc(i64 noundef 32) #15
  %5 = icmp eq ptr %4, null
  br i1 %5, label %6, label %7

6:                                                ; preds = %3
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.23)
  unreachable

7:                                                ; preds = %3
  store <2 x i64> <i64 8192, i64 0>, ptr %4, align 8, !tbaa !26
  %8 = getelementptr inbounds nuw i8, ptr %4, i64 24
  store i32 1, ptr %8, align 8, !tbaa !28
  %9 = tail call dereferenceable_or_null(8192) ptr @malloc(i64 noundef 8192) #15
  %10 = getelementptr inbounds nuw i8, ptr %4, i64 16
  store ptr %9, ptr %10, align 8, !tbaa !30
  %11 = icmp eq ptr %9, null
  br i1 %11, label %12, label %13

12:                                               ; preds = %7
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.23)
  unreachable

13:                                               ; preds = %7
  store ptr %4, ptr @stdout_buffer, align 8, !tbaa !25
  br label %18

14:                                               ; preds = %0
  %15 = getelementptr inbounds nuw i8, ptr %1, i64 16
  %16 = load ptr, ptr %15, align 8, !tbaa !30
  %17 = icmp eq ptr %16, null
  br i1 %17, label %28, label %18

18:                                               ; preds = %13, %14
  %19 = phi ptr [ %4, %13 ], [ %1, %14 ]
  %20 = phi ptr [ %9, %13 ], [ %16, %14 ]
  %21 = getelementptr inbounds nuw i8, ptr %19, i64 8
  %22 = load i64, ptr %21, align 8, !tbaa !31
  %23 = icmp eq i64 %22, 0
  br i1 %23, label %28, label %24

24:                                               ; preds = %18
  %25 = getelementptr inbounds nuw i8, ptr %19, i64 24
  %26 = load i32, ptr %25, align 8, !tbaa !28
  %27 = tail call i64 @"\01_write"(i32 noundef %26, ptr noundef nonnull %20, i64 noundef %22) #13
  store i64 0, ptr %21, align 8, !tbaa !31
  br label %28

28:                                               ; preds = %24, %18, %14
  ret void
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.umin.i64(i64, i64) #7

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #8

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #8

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #8

; Function Attrs: mustprogress nounwind willreturn allockind("free") memory(argmem: readwrite, inaccessiblemem: readwrite)
declare void @free(ptr allocptr noundef captures(none)) local_unnamed_addr #9

; Function Attrs: nounwind ssp uwtable(sync)
define internal void @println([2 x i64] %0) local_unnamed_addr #6 {
  %2 = extractvalue [2 x i64] %0, 0
  %3 = extractvalue [2 x i64] %0, 1
  %4 = inttoptr i64 %3 to ptr
  %5 = load ptr, ptr @stdout_buffer, align 8, !tbaa !25
  %6 = icmp eq ptr %5, null
  br i1 %6, label %7, label %18

7:                                                ; preds = %1
  %8 = tail call dereferenceable_or_null(32) ptr @malloc(i64 noundef 32) #15
  %9 = icmp eq ptr %8, null
  br i1 %9, label %10, label %11

10:                                               ; preds = %7
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.23)
  unreachable

11:                                               ; preds = %7
  store <2 x i64> <i64 8192, i64 0>, ptr %8, align 8, !tbaa !26
  %12 = getelementptr inbounds nuw i8, ptr %8, i64 24
  store i32 1, ptr %12, align 8, !tbaa !28
  %13 = tail call dereferenceable_or_null(8192) ptr @malloc(i64 noundef 8192) #15
  %14 = getelementptr inbounds nuw i8, ptr %8, i64 16
  store ptr %13, ptr %14, align 8, !tbaa !30
  %15 = icmp eq ptr %13, null
  br i1 %15, label %16, label %17

16:                                               ; preds = %11
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.23)
  unreachable

17:                                               ; preds = %11
  store ptr %8, ptr @stdout_buffer, align 8, !tbaa !25
  br label %18

18:                                               ; preds = %17, %1
  %19 = phi ptr [ %8, %17 ], [ %5, %1 ]
  %20 = shl i64 %2, 32
  %21 = icmp ne i64 %3, 0
  %22 = icmp ne i64 %20, 0
  %23 = and i1 %21, %22
  br i1 %23, label %27, label %24

24:                                               ; preds = %18
  %25 = getelementptr inbounds nuw i8, ptr %19, i64 8
  %26 = load i64, ptr %25, align 8, !tbaa !31
  br label %.loopexit10

27:                                               ; preds = %18
  %28 = ashr exact i64 %20, 32
  %29 = getelementptr inbounds nuw i8, ptr %19, i64 8
  %30 = getelementptr inbounds nuw i8, ptr %19, i64 16
  %31 = getelementptr inbounds nuw i8, ptr %19, i64 24
  %32 = load i64, ptr %29, align 8, !tbaa !31
  br label %33

33:                                               ; preds = %27, %49
  %34 = phi i64 [ %57, %49 ], [ %32, %27 ]
  %35 = phi i64 [ %59, %49 ], [ %28, %27 ]
  %36 = phi ptr [ %58, %49 ], [ %4, %27 ]
  %37 = load i64, ptr %19, align 8, !tbaa !32
  %38 = icmp eq i64 %34, %37
  %39 = load ptr, ptr %30, align 8, !tbaa !30
  br i1 %38, label %40, label %49

40:                                               ; preds = %33
  %41 = icmp eq ptr %39, null
  %42 = icmp eq i64 %34, 0
  %43 = or i1 %42, %41
  br i1 %43, label %49, label %44

44:                                               ; preds = %40
  %45 = load i32, ptr %31, align 8, !tbaa !28
  %46 = tail call i64 @"\01_write"(i32 noundef %45, ptr noundef nonnull %39, i64 noundef %34) #13
  store i64 0, ptr %29, align 8, !tbaa !31
  %47 = load i64, ptr %19, align 8, !tbaa !32
  %48 = load ptr, ptr %30, align 8, !tbaa !30
  br label %49

49:                                               ; preds = %44, %40, %33
  %50 = phi ptr [ %48, %44 ], [ %39, %40 ], [ %39, %33 ]
  %51 = phi i64 [ 0, %44 ], [ %34, %40 ], [ %34, %33 ]
  %52 = phi i64 [ %47, %44 ], [ %34, %40 ], [ %37, %33 ]
  %53 = sub i64 %52, %51
  %54 = tail call i64 @llvm.umin.i64(i64 %35, i64 %53)
  %55 = getelementptr inbounds nuw i8, ptr %50, i64 %51
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef align 1 %55, ptr noundef align 1 %36, i64 noundef %54, i1 noundef false) #13
  %56 = load i64, ptr %29, align 8, !tbaa !31
  %57 = add i64 %56, %54
  store i64 %57, ptr %29, align 8, !tbaa !31
  %58 = getelementptr inbounds nuw i8, ptr %36, i64 %54
  %59 = sub i64 %35, %54
  %60 = icmp eq i64 %59, 0
  br i1 %60, label %.loopexit10, label %33

.loopexit10:                                      ; preds = %49, %24
  %61 = phi i64 [ %26, %24 ], [ %57, %49 ]
  %62 = getelementptr inbounds nuw i8, ptr %19, i64 8
  %63 = getelementptr inbounds nuw i8, ptr %19, i64 16
  %64 = getelementptr inbounds nuw i8, ptr %19, i64 24
  br label %65

65:                                               ; preds = %.loopexit10, %86
  %66 = phi i64 [ %61, %.loopexit10 ], [ %92, %86 ]
  %67 = phi ptr [ @.str.1, %.loopexit10 ], [ %93, %86 ]
  %68 = load i64, ptr %19, align 8, !tbaa !32
  %69 = icmp eq i64 %66, %68
  %70 = load ptr, ptr %63, align 8, !tbaa !30
  br i1 %69, label %75, label %.thread

.thread:                                          ; preds = %65
  %71 = getelementptr inbounds nuw i8, ptr %70, i64 %66
  %72 = load i8, ptr %67, align 1
  store i8 %72, ptr %71, align 1
  %73 = load i64, ptr %62, align 8, !tbaa !31
  %74 = add i64 %73, 1
  store i64 %74, ptr %62, align 8, !tbaa !31
  br label %.loopexit

75:                                               ; preds = %65
  %76 = icmp eq ptr %70, null
  %77 = icmp eq i64 %66, 0
  %78 = or i1 %77, %76
  br i1 %78, label %86, label %79

79:                                               ; preds = %75
  %80 = load i32, ptr %64, align 8, !tbaa !28
  %81 = tail call i64 @"\01_write"(i32 noundef %80, ptr noundef nonnull %70, i64 noundef %66) #13
  store i64 0, ptr %62, align 8, !tbaa !31
  %82 = load i64, ptr %19, align 8, !tbaa !32
  %83 = load ptr, ptr %63, align 8, !tbaa !30
  %84 = icmp ne i64 %82, 0
  %85 = zext i1 %84 to i64
  br label %86

86:                                               ; preds = %79, %75
  %87 = phi ptr [ %83, %79 ], [ %70, %75 ]
  %88 = phi i64 [ 0, %79 ], [ %66, %75 ]
  %89 = phi i64 [ %85, %79 ], [ 0, %75 ]
  %90 = getelementptr inbounds nuw i8, ptr %87, i64 %88
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef align 1 %90, ptr noundef align 1 %67, i64 noundef %89, i1 noundef false) #13
  %91 = load i64, ptr %62, align 8, !tbaa !31
  %92 = add i64 %91, %89
  store i64 %92, ptr %62, align 8, !tbaa !31
  %93 = getelementptr inbounds nuw i8, ptr %67, i64 %89
  %94 = icmp eq i64 %89, 0
  br i1 %94, label %65, label %.loopexit

.loopexit:                                        ; preds = %86, %.thread
  ret void
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.smax.i32(i32, i32) #7

; Function Attrs: nounwind ssp uwtable(sync)
define internal [2 x i64] @int_to_str(i32 noundef %0) local_unnamed_addr #6 {
  %2 = alloca [10 x i8], align 1
  %3 = alloca [12 x i8], align 1
  call void @llvm.lifetime.start.p0(ptr nonnull %3) #13
  call void @llvm.lifetime.start.p0(ptr nonnull %2) #13
  %4 = icmp slt i32 %0, 0
  br i1 %4, label %5, label %8

5:                                                ; preds = %1
  %6 = getelementptr inbounds nuw i8, ptr %3, i64 1
  store i8 45, ptr %3, align 1, !tbaa !22
  %7 = sub i32 0, %0
  br label %8

8:                                                ; preds = %5, %1
  %9 = phi ptr [ %6, %5 ], [ %3, %1 ]
  %10 = phi i64 [ 1, %5 ], [ 0, %1 ]
  %11 = phi i32 [ %7, %5 ], [ %0, %1 ]
  br label %12

12:                                               ; preds = %12, %8
  %13 = phi i32 [ %11, %8 ], [ %15, %12 ]
  %14 = phi i64 [ 0, %8 ], [ %20, %12 ]
  %15 = udiv i32 %13, 10
  %16 = mul i32 %15, 246
  %17 = add i32 %16, %13
  %18 = trunc i32 %17 to i8
  %19 = add i8 %18, 48
  %20 = add i64 %14, 1
  %21 = getelementptr inbounds nuw i8, ptr %2, i64 %14
  store i8 %19, ptr %21, align 1, !tbaa !22
  %22 = icmp ult i32 %13, 10
  br i1 %22, label %23, label %12, !llvm.loop !33

23:                                               ; preds = %12
  %24 = add i64 %20, %10
  %25 = icmp ugt i64 %24, 11
  br i1 %25, label %.loopexit, label %26

26:                                               ; preds = %23
  %27 = icmp eq i64 %20, 0
  br i1 %27, label %.loopexit, label %28

28:                                               ; preds = %26
  %29 = icmp ult i64 %20, 8
  br i1 %29, label %.preheader, label %30

30:                                               ; preds = %28
  %31 = icmp ult i64 %20, 64
  br i1 %31, label %63, label %32

32:                                               ; preds = %30
  %33 = and i64 %20, -64
  br label %34

34:                                               ; preds = %34, %32
  %35 = phi i64 [ 0, %32 ], [ %54, %34 ]
  %36 = sub i64 %14, %35
  %37 = getelementptr inbounds nuw i8, ptr %2, i64 %36
  %38 = getelementptr inbounds i8, ptr %37, i64 -15
  %39 = getelementptr inbounds i8, ptr %37, i64 -31
  %40 = getelementptr inbounds i8, ptr %37, i64 -47
  %41 = getelementptr inbounds i8, ptr %37, i64 -63
  %42 = load <16 x i8>, ptr %38, align 1, !tbaa !22
  %43 = load <16 x i8>, ptr %39, align 1, !tbaa !22
  %44 = load <16 x i8>, ptr %40, align 1, !tbaa !22
  %45 = load <16 x i8>, ptr %41, align 1, !tbaa !22
  %46 = shufflevector <16 x i8> %42, <16 x i8> poison, <16 x i32> <i32 15, i32 14, i32 13, i32 12, i32 11, i32 10, i32 9, i32 8, i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %47 = shufflevector <16 x i8> %43, <16 x i8> poison, <16 x i32> <i32 15, i32 14, i32 13, i32 12, i32 11, i32 10, i32 9, i32 8, i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %48 = shufflevector <16 x i8> %44, <16 x i8> poison, <16 x i32> <i32 15, i32 14, i32 13, i32 12, i32 11, i32 10, i32 9, i32 8, i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %49 = shufflevector <16 x i8> %45, <16 x i8> poison, <16 x i32> <i32 15, i32 14, i32 13, i32 12, i32 11, i32 10, i32 9, i32 8, i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %50 = getelementptr inbounds nuw i8, ptr %9, i64 %35
  %51 = getelementptr inbounds nuw i8, ptr %50, i64 16
  %52 = getelementptr inbounds nuw i8, ptr %50, i64 32
  %53 = getelementptr inbounds nuw i8, ptr %50, i64 48
  store <16 x i8> %46, ptr %50, align 1, !tbaa !22
  store <16 x i8> %47, ptr %51, align 1, !tbaa !22
  store <16 x i8> %48, ptr %52, align 1, !tbaa !22
  store <16 x i8> %49, ptr %53, align 1, !tbaa !22
  %54 = add nuw i64 %35, 64
  %55 = icmp eq i64 %54, %33
  br i1 %55, label %56, label %34, !llvm.loop !34

56:                                               ; preds = %34
  %57 = or disjoint i64 %33, %10
  %58 = icmp eq i64 %20, %33
  br i1 %58, label %.loopexit, label %59

59:                                               ; preds = %56
  %60 = and i64 %20, 63
  %61 = and i64 %20, 56
  %62 = icmp eq i64 %61, 0
  br i1 %62, label %.preheader, label %63, !prof !35

63:                                               ; preds = %30, %59
  %64 = phi i64 [ %33, %59 ], [ 0, %30 ]
  %65 = and i64 %20, -8
  br label %66

66:                                               ; preds = %66, %63
  %67 = phi i64 [ %64, %63 ], [ %74, %66 ]
  %68 = sub i64 %14, %67
  %69 = getelementptr inbounds nuw i8, ptr %2, i64 %68
  %70 = getelementptr inbounds i8, ptr %69, i64 -7
  %71 = load <8 x i8>, ptr %70, align 1, !tbaa !22
  %72 = shufflevector <8 x i8> %71, <8 x i8> poison, <8 x i32> <i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %73 = getelementptr inbounds nuw i8, ptr %9, i64 %67
  store <8 x i8> %72, ptr %73, align 1, !tbaa !22
  %74 = add nuw i64 %67, 8
  %75 = icmp eq i64 %74, %65
  br i1 %75, label %76, label %66, !llvm.loop !36

76:                                               ; preds = %66
  %77 = and i64 %20, 7
  %78 = or disjoint i64 %65, %10
  %79 = icmp eq i64 %20, %65
  br i1 %79, label %.loopexit, label %.preheader

.preheader:                                       ; preds = %28, %59, %76
  %.ph = phi i64 [ %77, %76 ], [ %60, %59 ], [ %20, %28 ]
  %.ph17 = phi i64 [ %78, %76 ], [ %57, %59 ], [ %10, %28 ]
  br label %80

80:                                               ; preds = %.preheader, %80
  %81 = phi i64 [ %83, %80 ], [ %.ph, %.preheader ]
  %82 = phi i64 [ %86, %80 ], [ %.ph17, %.preheader ]
  %83 = add i64 %81, -1
  %84 = getelementptr inbounds nuw i8, ptr %2, i64 %83
  %85 = load i8, ptr %84, align 1, !tbaa !22
  %86 = add i64 %82, 1
  %87 = getelementptr inbounds nuw i8, ptr %3, i64 %82
  store i8 %85, ptr %87, align 1, !tbaa !22
  %88 = icmp eq i64 %83, 0
  br i1 %88, label %.loopexit, label %80, !llvm.loop !37

.loopexit:                                        ; preds = %80, %56, %76, %26, %23
  %89 = phi i64 [ 0, %23 ], [ %10, %26 ], [ %78, %76 ], [ %57, %56 ], [ %86, %80 ]
  call void @llvm.lifetime.end.p0(ptr nonnull %2) #13
  %90 = add i64 %89, 1
  %91 = tail call ptr @malloc(i64 noundef %90) #15
  %92 = icmp eq ptr %91, null
  br i1 %92, label %93, label %94

93:                                               ; preds = %.loopexit
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.23)
  unreachable

94:                                               ; preds = %.loopexit
  call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %91, ptr noundef nonnull align 1 %3, i64 noundef %89, i1 noundef false) #13
  %95 = getelementptr inbounds nuw i8, ptr %91, i64 %89
  store i8 0, ptr %95, align 1, !tbaa !22
  call void @llvm.lifetime.end.p0(ptr nonnull %3) #13
  %96 = and i64 %89, 4294967295
  %97 = insertvalue [2 x i64] poison, i64 %96, 0
  %98 = ptrtoint ptr %91 to i64
  %99 = insertvalue [2 x i64] %97, i64 %98, 1
  ret [2 x i64] %99
}

; Function Attrs: nounwind ssp uwtable(sync)
define internal i32 @str_to_int([2 x i64] %0) local_unnamed_addr #6 {
  %2 = extractvalue [2 x i64] %0, 0
  %3 = trunc i64 %2 to i32
  %4 = extractvalue [2 x i64] %0, 1
  %5 = inttoptr i64 %4 to ptr
  %6 = icmp eq i64 %4, 0
  %7 = icmp eq i32 %3, 0
  %8 = select i1 %6, i1 true, i1 %7
  br i1 %8, label %9, label %10

9:                                                ; preds = %1
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.12)
  unreachable

10:                                               ; preds = %1
  %11 = load i8, ptr %5, align 1, !tbaa !22
  switch i8 %11, label %15 [
    i8 45, label %12
    i8 43, label %12
  ]

12:                                               ; preds = %10, %10
  %13 = icmp eq i8 %11, 45
  %14 = select i1 %13, i32 -1, i32 1
  br label %15

15:                                               ; preds = %10, %12
  %16 = phi i32 [ %14, %12 ], [ 1, %10 ]
  %17 = phi i32 [ 1, %12 ], [ 0, %10 ]
  %18 = icmp slt i32 %17, %3
  br i1 %18, label %20, label %19

19:                                               ; preds = %15
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.13)
  unreachable

20:                                               ; preds = %15
  %21 = icmp slt i32 %16, 0
  %22 = select i1 %21, i64 2147483648, i64 2147483647
  %23 = zext nneg i32 %17 to i64
  %24 = and i64 %2, 4294967295
  br label %25

25:                                               ; preds = %20, %42
  %26 = phi i64 [ %23, %20 ], [ %45, %42 ]
  %27 = phi i64 [ 0, %20 ], [ %44, %42 ]
  %28 = getelementptr inbounds nuw i8, ptr %5, i64 %26
  %29 = load i8, ptr %28, align 1, !tbaa !22
  %30 = add i8 %29, -58
  %31 = icmp ult i8 %30, -10
  br i1 %31, label %32, label %33

32:                                               ; preds = %25
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.14)
  unreachable

33:                                               ; preds = %25
  %34 = add nsw i8 %29, -48
  %35 = zext nneg i8 %34 to i64
  %36 = sub nuw nsw i64 %22, %35
  %37 = trunc nuw i64 %36 to i32
  %38 = udiv i32 %37, 10
  %39 = zext nneg i32 %38 to i64
  %40 = icmp sgt i64 %27, %39
  br i1 %40, label %41, label %42

41:                                               ; preds = %33
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.15)
  unreachable

42:                                               ; preds = %33
  %43 = mul nsw i64 %27, 10
  %44 = add nsw i64 %43, %35
  %45 = add nuw nsw i64 %26, 1
  %46 = icmp eq i64 %45, %24
  br i1 %46, label %47, label %25, !llvm.loop !38

47:                                               ; preds = %42
  %48 = trunc i64 %44 to i32
  %49 = mul i32 %16, %48
  ret i32 %49
}

; Function Attrs: nofree noreturn
declare void @exit(i32 noundef) local_unnamed_addr #10

; Function Attrs: nofree nounwind
declare noundef i32 @fprintf(ptr noundef captures(none), ptr noundef readonly captures(none), ...) local_unnamed_addr #11

; Function Attrs: nofree nounwind
declare noundef i32 @fflush(ptr noundef captures(none)) local_unnamed_addr #11

; Function Attrs: nounwind ssp uwtable(sync)
define internal [2 x i64] @mml_args_to_array(i32 noundef %0, ptr nofree noundef readonly captures(none) %1) local_unnamed_addr #6 {
  %3 = tail call i32 @llvm.smax.i32(i32 %0, i32 1)
  %4 = add nsw i32 %3, -1
  %5 = icmp eq i32 %4, 0
  br i1 %5, label %.loopexit8, label %6

6:                                                ; preds = %2
  %7 = zext nneg i32 %4 to i64
  %8 = shl nuw nsw i64 %7, 4
  %9 = tail call ptr @malloc(i64 noundef %8) #15
  %10 = icmp eq ptr %9, null
  br i1 %10, label %13, label %11

11:                                               ; preds = %6
  %12 = icmp sgt i32 %0, 1
  br i1 %12, label %16, label %14

13:                                               ; preds = %6
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.23)
  unreachable

14:                                               ; preds = %11
  %15 = ptrtoint ptr %9 to i64
  br label %.loopexit8

16:                                               ; preds = %11
  %17 = zext nneg i32 %3 to i64
  %18 = shl nuw nsw i64 %17, 4
  %19 = add nsw i64 %18, -16
  tail call void @llvm.memset.p0.i64(ptr nonnull align 8 %9, i8 0, i64 %19, i1 false)
  %20 = ptrtoint ptr %9 to i64
  br label %25

.loopexit8:                                       ; preds = %42, %2, %14
  %21 = phi i64 [ 0, %2 ], [ %15, %14 ], [ %20, %42 ]
  %22 = phi i64 [ 0, %2 ], [ %7, %14 ], [ %7, %42 ]
  %23 = insertvalue [2 x i64] poison, i64 %22, 0
  %24 = insertvalue [2 x i64] %23, i64 %21, 1
  ret [2 x i64] %24

25:                                               ; preds = %16, %42
  %26 = phi i64 [ 0, %16 ], [ %27, %42 ]
  %27 = add nuw nsw i64 %26, 1
  %28 = getelementptr inbounds nuw [8 x i8], ptr %1, i64 %27
  %29 = load ptr, ptr %28, align 8, !tbaa !13
  %30 = tail call i64 @strlen(ptr noundef nonnull dereferenceable(1) %29) #13
  %31 = icmp ugt i64 %30, 2147483647
  br i1 %31, label %.loopexit, label %32

.loopexit:                                        ; preds = %25
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.24)
  unreachable

32:                                               ; preds = %25
  %33 = icmp eq i64 %30, 0
  br i1 %33, label %42, label %34

34:                                               ; preds = %32
  %35 = add nuw nsw i64 %30, 1
  %36 = tail call ptr @malloc(i64 noundef %35) #15
  %37 = icmp eq ptr %36, null
  br i1 %37, label %38, label %39

38:                                               ; preds = %34
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.23)
  unreachable

39:                                               ; preds = %34
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %36, ptr noundef nonnull align 1 %29, i64 noundef %30, i1 noundef false) #13
  %40 = getelementptr inbounds nuw i8, ptr %36, i64 %30
  store i8 0, ptr %40, align 1, !tbaa !22
  %41 = ptrtoint ptr %36 to i64
  br label %42

42:                                               ; preds = %39, %32
  %43 = phi i64 [ %41, %39 ], [ 0, %32 ]
  %44 = getelementptr inbounds nuw [16 x i8], ptr %9, i64 %26
  store i64 %30, ptr %44, align 8
  %45 = getelementptr inbounds nuw i8, ptr %44, i64 8
  store i64 %43, ptr %45, align 8, !tbaa !13
  %46 = icmp eq i64 %27, %7
  br i1 %46, label %.loopexit8, label %25, !llvm.loop !39
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #12

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.experimental.memset.pattern.p0.i32.i64(ptr writeonly captures(none), i32, i64, i1 immarg) #12

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.vector.reduce.add.v4i32(<4 x i32>) #7

attributes #0 = { nounwind "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #1 = { mustprogress nofree nounwind willreturn allockind("alloc,uninitialized") allocsize(0) memory(inaccessiblemem: readwrite, errnomem: write) "alloc-family"="malloc" "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #2 = { cold noreturn nounwind ssp uwtable(sync) "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #3 = { "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #4 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: read) "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #5 = { cold nofree noreturn nounwind "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #6 = { nounwind ssp uwtable(sync) "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #7 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #8 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #9 = { mustprogress nounwind willreturn allockind("free") memory(argmem: readwrite, inaccessiblemem: readwrite) "alloc-family"="malloc" "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #10 = { nofree noreturn "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #11 = { nofree nounwind "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #12 = { nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #13 = { nounwind }
attributes #14 = { cold noreturn nounwind }
attributes #15 = { allocsize(0) }

!llvm.ident = !{!0}
!llvm.errno.tbaa = !{!1}
!llvm.module.flags = !{!6, !7, !8, !9}

!0 = !{!"Homebrew clang version 23.1.1"}
!1 = !{!2, !3, i64 0}
!2 = !{!"__libc_errno", !3, i64 0}
!3 = !{!"int", !4, i64 0}
!4 = !{!"omnipotent char", !5, i64 0}
!5 = !{!"Simple C/C++ TBAA"}
!6 = !{i32 2, !"SDK Version", [2 x i32] [i32 26, i32 5]}
!7 = !{i32 8, !"PIC Level", i32 2}
!8 = !{i32 7, !"uwtable", i32 1}
!9 = !{i32 7, !"frame-pointer", i32 4}
!10 = !{!11, !11, i64 0}
!11 = !{!"p1 _ZTS7__sFILE", !12, i64 0}
!12 = !{!"any pointer", !4, i64 0}
!13 = !{!14, !14, i64 0}
!14 = !{!"p1 omnipotent char", !12, i64 0}
!15 = !{!3, !3, i64 0}
!16 = distinct !{!16, !17, !18}
!17 = !{!"llvm.loop.isvectorized", i32 1}
!18 = !{!"llvm.loop.unroll.runtime.disable"}
!19 = !{!"branch_weights", i32 4, i32 12}
!20 = distinct !{!20, !17, !18}
!21 = distinct !{!21, !18, !17}
!22 = !{!4, !4, i64 0}
!23 = distinct !{!23, !24}
!24 = !{!"llvm.loop.mustprogress"}
!25 = !{!12, !12, i64 0}
!26 = !{!27, !27, i64 0}
!27 = !{!"long", !4, i64 0}
!28 = !{!29, !3, i64 24}
!29 = !{!"", !27, i64 0, !27, i64 8, !14, i64 16, !3, i64 24}
!30 = !{!29, !14, i64 16}
!31 = !{!29, !27, i64 8}
!32 = !{!29, !27, i64 0}
!33 = distinct !{!33, !24}
!34 = distinct !{!34, !24, !17, !18}
!35 = !{!"branch_weights", i32 8, i32 56}
!36 = distinct !{!36, !24, !17, !18}
!37 = distinct !{!37, !24, !18, !17}
!38 = distinct !{!38, !24}
!39 = distinct !{!39, !24}
