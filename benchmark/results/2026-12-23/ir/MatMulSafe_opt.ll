; ModuleID = 'MatMulSafe_opt.bc'
source_filename = "llvm-link"
target datalayout = "e-m:o-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-n32:64-S128-Fn32"
target triple = "arm64-apple-macosx26.0.0"

%struct.IntArray = type { i32, ptr }

@str.0 = private unnamed_addr constant [16 x i8] c"Trace Checksum: ", align 1
@.str.1 = private unnamed_addr constant [2 x i8] c"\0A\00", align 1
@__stderrp = external local_unnamed_addr global ptr, align 8
@.str.17 = private unnamed_addr constant [51 x i8] c"IntArray index out of bounds: %lld (length: %lld)\0A\00", align 1
@.str.22 = private unnamed_addr constant [8 x i8] c"panic: \00", align 1
@.str.23 = private unnamed_addr constant [14 x i8] c"out of memory\00", align 1
@stdout_buffer = internal unnamed_addr global ptr null, align 8
@.str.24 = private unnamed_addr constant [27 x i8] c"length exceeds Int32 range\00", align 1

; Function Attrs: nounwind
define internal void @matmulsafe_main() local_unnamed_addr #0 {
entry:
  %0 = tail call dereferenceable_or_null(1000000) ptr @malloc(i64 noundef 1000000) #12
  %1 = icmp eq ptr %0, null
  br i1 %1, label %2, label %matmulsafe__anon_148.exit

2:                                                ; preds = %entry
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.23)
  unreachable

matmulsafe__anon_148.exit:                        ; preds = %entry
  %.fr = freeze %struct.IntArray { i32 250000, ptr poison }
  %3 = tail call dereferenceable_or_null(1000000) ptr @malloc(i64 noundef 1000000) #12
  %4 = icmp eq ptr %3, null
  br i1 %4, label %5, label %matmulsafe__anon_148.exit2

5:                                                ; preds = %matmulsafe__anon_148.exit
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.23)
  unreachable

matmulsafe__anon_148.exit2:                       ; preds = %matmulsafe__anon_148.exit
  %6 = tail call dereferenceable_or_null(1000000) ptr @malloc(i64 noundef 1000000) #12
  %7 = icmp eq ptr %6, null
  br i1 %7, label %8, label %matmulsafe__anon_148.exit4

8:                                                ; preds = %matmulsafe__anon_148.exit2
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.23)
  unreachable

matmulsafe__anon_148.exit4:                       ; preds = %matmulsafe__anon_148.exit2
  %.fca.0.extract.i.i.i = extractvalue %struct.IntArray %.fr, 0
  %smax.i = tail call i32 @llvm.smax.i32(i32 %.fca.0.extract.i.i.i, i32 0)
  %wide.trip.count.i = zext nneg i32 %smax.i to i64
  br label %tailrec.then.12.i.i

tailrec.then.12.i.i:                              ; preds = %matmulsafe__anon_142.exit.i.i, %matmulsafe__anon_148.exit4
  %indvars.iv.i.i = phi i64 [ %indvars.iv.next.i.i, %matmulsafe__anon_142.exit.i.i ], [ 0, %matmulsafe__anon_148.exit4 ]
  %9 = phi i32 [ %16, %matmulsafe__anon_142.exit.i.i ], [ 42, %matmulsafe__anon_148.exit4 ]
  %exitcond.not.i = icmp eq i64 %indvars.iv.i.i, %wide.trip.count.i
  br i1 %exitcond.not.i, label %.split.us.i.i, label %matmulsafe__anon_142.exit.i.i

.split.us.i.i:                                    ; preds = %tailrec.then.12.i.i
  %10 = load ptr, ptr @__stderrp, align 8, !tbaa !10
  %11 = sext i32 %.fca.0.extract.i.i.i to i64
  %12 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %10, ptr noundef nonnull @.str.17, i64 noundef %wide.trip.count.i, i64 noundef %11) #13
  %13 = load ptr, ptr @__stderrp, align 8, !tbaa !10
  %14 = tail call i32 @fflush(ptr noundef %13)
  tail call void @exit(i32 noundef 1) #14
  unreachable

matmulsafe__anon_142.exit.i.i:                    ; preds = %tailrec.then.12.i.i
  %15 = mul i32 %9, 25173
  %16 = add i32 %15, 13849
  %.lhs.trunc.i = trunc i32 %16 to i16
  %17 = urem i16 %.lhs.trunc.i, 100
  %.zext.i = zext nneg i16 %17 to i32
  %18 = add nsw i32 %.zext.i, -50
  %19 = getelementptr inbounds nuw [4 x i8], ptr %0, i64 %indvars.iv.i.i
  store i32 %18, ptr %19, align 4, !tbaa !13
  %indvars.iv.next.i.i = add nuw nsw i64 %indvars.iv.i.i, 1
  %exitcond5.not.i = icmp eq i64 %indvars.iv.next.i.i, 250000
  br i1 %exitcond5.not.i, label %tailrec.then.12.i.i12, label %tailrec.then.12.i.i

tailrec.then.12.i.i12:                            ; preds = %matmulsafe__anon_142.exit.i.i, %matmulsafe__anon_142.exit.i.i15
  %indvars.iv.i.i13 = phi i64 [ %indvars.iv.next.i.i18, %matmulsafe__anon_142.exit.i.i15 ], [ 0, %matmulsafe__anon_142.exit.i.i ]
  %20 = phi i32 [ %27, %matmulsafe__anon_142.exit.i.i15 ], [ 1337, %matmulsafe__anon_142.exit.i.i ]
  %exitcond.not.i14 = icmp eq i64 %indvars.iv.i.i13, %wide.trip.count.i
  br i1 %exitcond.not.i14, label %.split.us.i.i20, label %matmulsafe__anon_142.exit.i.i15

.split.us.i.i20:                                  ; preds = %tailrec.then.12.i.i12
  %21 = load ptr, ptr @__stderrp, align 8, !tbaa !10
  %22 = sext i32 %.fca.0.extract.i.i.i to i64
  %23 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %21, ptr noundef nonnull @.str.17, i64 noundef %wide.trip.count.i, i64 noundef %22) #13
  %24 = load ptr, ptr @__stderrp, align 8, !tbaa !10
  %25 = tail call i32 @fflush(ptr noundef %24)
  tail call void @exit(i32 noundef 1) #14
  unreachable

matmulsafe__anon_142.exit.i.i15:                  ; preds = %tailrec.then.12.i.i12
  %26 = mul i32 %20, 25173
  %27 = add i32 %26, 13849
  %.lhs.trunc.i16 = trunc i32 %27 to i16
  %28 = urem i16 %.lhs.trunc.i16, 100
  %.zext.i17 = zext nneg i16 %28 to i32
  %29 = add nsw i32 %.zext.i17, -50
  %30 = getelementptr inbounds nuw [4 x i8], ptr %3, i64 %indvars.iv.i.i13
  store i32 %29, ptr %30, align 4, !tbaa !13
  %indvars.iv.next.i.i18 = add nuw nsw i64 %indvars.iv.i.i13, 1
  %exitcond5.not.i19 = icmp eq i64 %indvars.iv.next.i.i18, 250000
  br i1 %exitcond5.not.i19, label %tailrec.then.24.lr.ph.split.us.split.split.split.us.i.i.i, label %tailrec.then.12.i.i12

tailrec.then.24.lr.ph.split.us.split.split.split.us.i.i.i: ; preds = %matmulsafe__anon_142.exit.i.i15, %matmulsafe_mat_mul_j_92.exit.loopexit.i.i
  %indvars.iv.i = phi i64 [ %indvars.iv.next.i, %matmulsafe_mat_mul_j_92.exit.loopexit.i.i ], [ 0, %matmulsafe__anon_142.exit.i.i15 ]
  %31 = mul nuw nsw i64 %indvars.iv.i, 500
  %32 = trunc nuw nsw i64 %31 to i32
  %smax.i.i.i = tail call i32 @llvm.smax.i32(i32 %32, i32 %.fca.0.extract.i.i.i)
  %33 = sub nsw i32 %smax.i.i.i, %32
  %wide.trip.count.i.i.i = zext i32 %33 to i64
  %invariant.gep.i.i = getelementptr inbounds nuw [4 x i8], ptr %0, i64 %31
  br label %tailrec.then.24.us.us85.i.i.i

tailrec.then.24.us.us85.i.i.i:                    ; preds = %matmulsafe__anon_142.exit.us.us.i.i.i, %tailrec.then.24.lr.ph.split.us.split.split.split.us.i.i.i
  %indvars.iv.i.i23 = phi i64 [ %indvars.iv.next.i.i24, %matmulsafe__anon_142.exit.us.us.i.i.i ], [ 0, %tailrec.then.24.lr.ph.split.us.split.split.split.us.i.i.i ]
  %34 = trunc nuw nsw i64 %indvars.iv.i.i23 to i32
  br label %tailrec.then.18.i.us56.us.i.i.i

tailrec.then.18.i.us56.us.i.i.i:                  ; preds = %matmulsafe__anon_146.exit4.i.us.us.i.i.i, %tailrec.then.24.us.us85.i.i.i
  %indvars.iv.i.i.i = phi i64 [ 0, %tailrec.then.24.us.us85.i.i.i ], [ %indvars.iv.next.i.i.i, %matmulsafe__anon_146.exit4.i.us.us.i.i.i ]
  %35 = phi i32 [ 0, %tailrec.then.24.us.us85.i.i.i ], [ %45, %matmulsafe__anon_146.exit4.i.us.us.i.i.i ]
  %36 = trunc i64 %indvars.iv.i.i.i to i32
  %37 = mul i32 %36, 500
  %38 = add nsw i32 %37, %34
  %exitcond120.not.i.i.i = icmp eq i64 %indvars.iv.i.i.i, %wide.trip.count.i.i.i
  br i1 %exitcond120.not.i.i.i, label %.split.i.i.i.i, label %matmulsafe__anon_146.exit.i.us.us.i.i.i

matmulsafe__anon_146.exit.i.us.us.i.i.i:          ; preds = %tailrec.then.18.i.us56.us.i.i.i
  %39 = icmp slt i32 %38, %.fca.0.extract.i.i.i
  br i1 %39, label %matmulsafe__anon_146.exit4.i.us.us.i.i.i, label %.split19.us.i.i.i.i

matmulsafe__anon_146.exit4.i.us.us.i.i.i:         ; preds = %matmulsafe__anon_146.exit.i.us.us.i.i.i
  %gep.i.i = getelementptr inbounds nuw [4 x i8], ptr %invariant.gep.i.i, i64 %indvars.iv.i.i.i
  %40 = load i32, ptr %gep.i.i, align 4, !tbaa !13
  %41 = zext nneg i32 %38 to i64
  %42 = getelementptr inbounds nuw [4 x i8], ptr %3, i64 %41
  %43 = load i32, ptr %42, align 4, !tbaa !13
  %indvars.iv.next.i.i.i = add nuw nsw i64 %indvars.iv.i.i.i, 1
  %44 = mul nsw i32 %43, %40
  %45 = add nsw i32 %44, %35
  %exitcond.not.i.us.us.i.i.i = icmp eq i64 %indvars.iv.next.i.i.i, 500
  br i1 %exitcond.not.i.us.us.i.i.i, label %matmulsafe_mat_mul_k_93.exit.loopexit.us.us.i.i.i, label %tailrec.then.18.i.us56.us.i.i.i

matmulsafe__anon_142.exit.us.us.i.i.i:            ; preds = %matmulsafe_mat_mul_k_93.exit.loopexit.us.us.i.i.i
  %46 = getelementptr inbounds nuw [4 x i8], ptr %6, i64 %47
  store i32 %45, ptr %46, align 4, !tbaa !13
  %indvars.iv.next.i.i24 = add nuw nsw i64 %indvars.iv.i.i23, 1
  %exitcond121.not.i.i.i = icmp eq i64 %indvars.iv.next.i.i24, 500
  br i1 %exitcond121.not.i.i.i, label %matmulsafe_mat_mul_j_92.exit.loopexit.i.i, label %tailrec.then.24.us.us85.i.i.i

matmulsafe_mat_mul_k_93.exit.loopexit.us.us.i.i.i: ; preds = %matmulsafe__anon_146.exit4.i.us.us.i.i.i
  %47 = add nuw nsw i64 %indvars.iv.i.i23, %31
  %exitcond.not.i.i = icmp eq i64 %indvars.iv.i.i23, %wide.trip.count.i.i.i
  br i1 %exitcond.not.i.i, label %.split.us.i.loopexit82.i.i, label %matmulsafe__anon_142.exit.us.us.i.i.i

.split.i.i.i.i:                                   ; preds = %tailrec.then.18.i.us56.us.i.i.i
  %48 = load ptr, ptr @__stderrp, align 8, !tbaa !10
  %49 = sext i32 %smax.i.i.i to i64
  %50 = sext i32 %.fca.0.extract.i.i.i to i64
  %51 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %48, ptr noundef nonnull @.str.17, i64 noundef %49, i64 noundef %50) #13
  %52 = load ptr, ptr @__stderrp, align 8, !tbaa !10
  %53 = tail call i32 @fflush(ptr noundef %52)
  tail call void @exit(i32 noundef 1) #14
  unreachable

.split19.us.i.i.i.i:                              ; preds = %matmulsafe__anon_146.exit.i.us.us.i.i.i
  %54 = load ptr, ptr @__stderrp, align 8, !tbaa !10
  %55 = sext i32 %38 to i64
  %56 = sext i32 %.fca.0.extract.i.i.i to i64
  %57 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %54, ptr noundef nonnull @.str.17, i64 noundef %55, i64 noundef %56) #13
  %58 = load ptr, ptr @__stderrp, align 8, !tbaa !10
  %59 = tail call i32 @fflush(ptr noundef %58)
  tail call void @exit(i32 noundef 1) #14
  unreachable

.split.us.i.loopexit82.i.i:                       ; preds = %matmulsafe_mat_mul_k_93.exit.loopexit.us.us.i.i.i
  %sext.i = shl i64 %47, 32
  %60 = ashr exact i64 %sext.i, 32
  %61 = load ptr, ptr @__stderrp, align 8, !tbaa !10
  %62 = sext i32 %.fca.0.extract.i.i.i to i64
  %63 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %61, ptr noundef nonnull @.str.17, i64 noundef %60, i64 noundef %62) #13
  %64 = load ptr, ptr @__stderrp, align 8, !tbaa !10
  %65 = tail call i32 @fflush(ptr noundef %64)
  tail call void @exit(i32 noundef 1) #14
  unreachable

matmulsafe_mat_mul_j_92.exit.loopexit.i.i:        ; preds = %matmulsafe__anon_142.exit.us.us.i.i.i
  %indvars.iv.next.i = add nuw nsw i64 %indvars.iv.i, 1
  %exitcond99.not.i.i = icmp eq i64 %indvars.iv.next.i, 500
  br i1 %exitcond99.not.i.i, label %matmulsafe_mat_mul.exit, label %tailrec.then.24.lr.ph.split.us.split.split.split.us.i.i.i

matmulsafe_mat_mul.exit:                          ; preds = %matmulsafe_mat_mul_j_92.exit.loopexit.i.i
  %.pre.i = sext i32 %.fca.0.extract.i.i.i to i64
  %66 = add nsw i64 %.pre.i, 500
  %min.iters.check = icmp ult i64 %66, 2004
  br i1 %min.iters.check, label %tailrec.then.12.i.i29.preheader, label %vector.ph

vector.ph:                                        ; preds = %matmulsafe_mat_mul.exit
  %67 = udiv i64 %66, 501
  %68 = tail call i64 @llvm.umin.i64(i64 %67, i64 499)
  %69 = add nuw nsw i64 %68, 1
  %n.mod.vf = and i64 %69, 3
  %70 = icmp eq i64 %n.mod.vf, 0
  %71 = select i1 %70, i64 4, i64 %n.mod.vf
  %n.vec = sub nsw i64 %69, %71
  br label %vector.body

vector.body:                                      ; preds = %vector.body, %vector.ph
  %index = phi i64 [ 0, %vector.ph ], [ %index.next, %vector.body ]
  %vec.phi = phi i32 [ 0, %vector.ph ], [ %83, %vector.body ]
  %vec.phi105 = phi i32 [ 0, %vector.ph ], [ %84, %vector.body ]
  %vec.phi106 = phi i32 [ 0, %vector.ph ], [ %85, %vector.body ]
  %vec.phi107 = phi i32 [ 0, %vector.ph ], [ %86, %vector.body ]
  %.idx = mul nuw nsw i64 %index, 2004
  %72 = getelementptr inbounds nuw i8, ptr %6, i64 %.idx
  %.idx110 = mul nuw i64 %index, 2004
  %73 = getelementptr inbounds nuw i8, ptr %6, i64 %.idx110
  %74 = getelementptr inbounds nuw i8, ptr %73, i64 2004
  %.idx111 = mul nuw i64 %index, 2004
  %75 = getelementptr inbounds nuw i8, ptr %6, i64 %.idx111
  %76 = getelementptr inbounds nuw i8, ptr %75, i64 4008
  %.idx112 = mul nuw i64 %index, 2004
  %77 = getelementptr inbounds nuw i8, ptr %6, i64 %.idx112
  %78 = getelementptr inbounds nuw i8, ptr %77, i64 6012
  %79 = load i32, ptr %72, align 4, !tbaa !13
  %80 = load i32, ptr %74, align 4, !tbaa !13
  %81 = load i32, ptr %76, align 4, !tbaa !13
  %82 = load i32, ptr %78, align 4, !tbaa !13
  %83 = add i32 %79, %vec.phi
  %84 = add i32 %80, %vec.phi105
  %85 = add i32 %81, %vec.phi106
  %86 = add i32 %82, %vec.phi107
  %index.next = add nuw i64 %index, 4
  %87 = icmp eq i64 %index.next, %n.vec
  br i1 %87, label %middle.block, label %vector.body, !llvm.loop !14

middle.block:                                     ; preds = %vector.body
  %bin.rdx = add i32 %84, %83
  %bin.rdx108 = add i32 %85, %bin.rdx
  %bin.rdx109 = add i32 %86, %bin.rdx108
  br label %tailrec.then.12.i.i29.preheader

tailrec.then.12.i.i29.preheader:                  ; preds = %matmulsafe_mat_mul.exit, %middle.block
  %indvars.iv.i30.ph = phi i64 [ 0, %matmulsafe_mat_mul.exit ], [ %n.vec, %middle.block ]
  %.ph = phi i32 [ 0, %matmulsafe_mat_mul.exit ], [ %bin.rdx109, %middle.block ]
  br label %tailrec.then.12.i.i29

tailrec.then.12.i.i29:                            ; preds = %tailrec.then.12.i.i29.preheader, %matmulsafe__anon_146.exit.i.i
  %indvars.iv.i30 = phi i64 [ %indvars.iv.next.i31, %matmulsafe__anon_146.exit.i.i ], [ %indvars.iv.i30.ph, %tailrec.then.12.i.i29.preheader ]
  %88 = phi i32 [ %97, %matmulsafe__anon_146.exit.i.i ], [ %.ph, %tailrec.then.12.i.i29.preheader ]
  %89 = mul nuw nsw i64 %indvars.iv.i30, 501
  %90 = icmp slt i64 %89, %.pre.i
  br i1 %90, label %matmulsafe__anon_146.exit.i.i, label %.split.i.i

.split.i.i:                                       ; preds = %tailrec.then.12.i.i29
  %91 = load ptr, ptr @__stderrp, align 8, !tbaa !10
  %92 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %91, ptr noundef nonnull @.str.17, i64 noundef %89, i64 noundef %.pre.i) #13
  %93 = load ptr, ptr @__stderrp, align 8, !tbaa !10
  %94 = tail call i32 @fflush(ptr noundef %93)
  tail call void @exit(i32 noundef 1) #14
  unreachable

matmulsafe__anon_146.exit.i.i:                    ; preds = %tailrec.then.12.i.i29
  %95 = getelementptr inbounds nuw [4 x i8], ptr %6, i64 %89
  %96 = load i32, ptr %95, align 4, !tbaa !13
  %indvars.iv.next.i31 = add nuw nsw i64 %indvars.iv.i30, 1
  %97 = add nsw i32 %96, %88
  %exitcond.not.i.i32 = icmp eq i64 %indvars.iv.next.i31, 500
  br i1 %exitcond.not.i.i32, label %matmulsafe_trace.exit, label %tailrec.then.12.i.i29, !llvm.loop !17

matmulsafe_trace.exit:                            ; preds = %matmulsafe__anon_146.exit.i.i
  %98 = tail call [2 x i64] @int_to_str(i32 %97)
  %.fca.1.extract.i = extractvalue [2 x i64] %98, 1
  %99 = inttoptr i64 %.fca.1.extract.i to ptr
  %.not.i.i34 = icmp eq i64 %.fca.1.extract.i, 0
  br i1 %.not.i.i34, label %100, label %105

100:                                              ; preds = %matmulsafe_trace.exit
  %101 = tail call dereferenceable_or_null(17) ptr @malloc(i64 noundef 17) #12
  %102 = icmp eq ptr %101, null
  br i1 %102, label %103, label %matmulsafe_op.plus_plus.2.exit.thread

103:                                              ; preds = %100
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.23)
  unreachable

matmulsafe_op.plus_plus.2.exit.thread:            ; preds = %100
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 dereferenceable(16) %101, ptr noundef nonnull align 1 dereferenceable(16) @str.0, i64 noundef 16, i1 noundef false) #13
  %104 = getelementptr inbounds nuw i8, ptr %101, i64 16
  store i8 0, ptr %104, align 1, !tbaa !18
  br label %matmulsafe__anon_152.exit45

105:                                              ; preds = %matmulsafe_trace.exit
  %.fca.0.extract.i = extractvalue [2 x i64] %98, 0
  %sext = shl i64 %.fca.0.extract.i, 32
  %106 = ashr exact i64 %sext, 32
  %107 = add nsw i64 %106, 16
  %108 = icmp ugt i64 %107, 2147483647
  br i1 %108, label %109, label %110

109:                                              ; preds = %105
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.24)
  unreachable

110:                                              ; preds = %105
  %111 = add nsw i64 %106, 17
  %112 = tail call ptr @malloc(i64 noundef %111) #12
  %113 = icmp eq ptr %112, null
  br i1 %113, label %114, label %115

114:                                              ; preds = %110
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.23)
  unreachable

115:                                              ; preds = %110
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 dereferenceable(16) %112, ptr noundef nonnull align 1 dereferenceable(16) @str.0, i64 noundef 16, i1 noundef false) #13
  %116 = getelementptr inbounds nuw i8, ptr %112, i64 16
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %116, ptr noundef nonnull align 1 %99, i64 noundef %106, i1 noundef false) #13
  %117 = getelementptr inbounds nuw i8, ptr %112, i64 %107
  store i8 0, ptr %117, align 1, !tbaa !18
  tail call void @free(ptr noundef nonnull %99)
  br label %matmulsafe__anon_152.exit45

matmulsafe__anon_152.exit45:                      ; preds = %matmulsafe_op.plus_plus.2.exit.thread, %115
  %.in.i.i50 = phi ptr [ %101, %matmulsafe_op.plus_plus.2.exit.thread ], [ %112, %115 ]
  %.sroa.0.sroa.0.0.extract.trunc.i.i49 = phi i64 [ 16, %matmulsafe_op.plus_plus.2.exit.thread ], [ %107, %115 ]
  %118 = ptrtoint ptr %.in.i.i50 to i64
  %.fca.0.insert.i38 = insertvalue [2 x i64] poison, i64 %.sroa.0.sroa.0.0.extract.trunc.i.i49, 0
  %.fca.1.insert.i39 = insertvalue [2 x i64] %.fca.0.insert.i38, i64 %118, 1
  tail call void @println([2 x i64] %.fca.1.insert.i39)
  tail call void @free(ptr noundef nonnull %.in.i.i50)
  tail call void @free(ptr noundef nonnull %6)
  tail call void @free(ptr noundef nonnull %3)
  tail call void @free(ptr noundef nonnull %0)
  ret void
}

; Function Attrs: nounwind
define noundef i32 @main(i32 %0, ptr nofree readnone captures(none) %1) local_unnamed_addr #0 {
entry:
  tail call void @matmulsafe_main()
  tail call void @mml_sys_flush()
  ret i32 0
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
  %1 = load ptr, ptr @stdout_buffer, align 8, !tbaa !19
  %2 = icmp eq ptr %1, null
  br i1 %2, label %3, label %14

3:                                                ; preds = %0
  %4 = tail call dereferenceable_or_null(32) ptr @malloc(i64 noundef 32) #12
  %5 = icmp eq ptr %4, null
  br i1 %5, label %6, label %7

6:                                                ; preds = %3
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.23)
  unreachable

7:                                                ; preds = %3
  store <2 x i64> <i64 8192, i64 0>, ptr %4, align 8, !tbaa !20
  %8 = getelementptr inbounds nuw i8, ptr %4, i64 24
  store i32 1, ptr %8, align 8, !tbaa !22
  %9 = tail call dereferenceable_or_null(8192) ptr @malloc(i64 noundef 8192) #12
  %10 = getelementptr inbounds nuw i8, ptr %4, i64 16
  store ptr %9, ptr %10, align 8, !tbaa !25
  %11 = icmp eq ptr %9, null
  br i1 %11, label %12, label %13

12:                                               ; preds = %7
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.23)
  unreachable

13:                                               ; preds = %7
  store ptr %4, ptr @stdout_buffer, align 8, !tbaa !19
  br label %18

14:                                               ; preds = %0
  %15 = getelementptr inbounds nuw i8, ptr %1, i64 16
  %16 = load ptr, ptr %15, align 8, !tbaa !25
  %17 = icmp eq ptr %16, null
  br i1 %17, label %28, label %18

18:                                               ; preds = %13, %14
  %19 = phi ptr [ %4, %13 ], [ %1, %14 ]
  %20 = phi ptr [ %9, %13 ], [ %16, %14 ]
  %21 = getelementptr inbounds nuw i8, ptr %19, i64 8
  %22 = load i64, ptr %21, align 8, !tbaa !26
  %23 = icmp eq i64 %22, 0
  br i1 %23, label %28, label %24

24:                                               ; preds = %18
  %25 = getelementptr inbounds nuw i8, ptr %19, i64 24
  %26 = load i32, ptr %25, align 8, !tbaa !22
  %27 = tail call i64 @"\01_write"(i32 noundef %26, ptr noundef nonnull %20, i64 noundef %22) #13
  store i64 0, ptr %21, align 8, !tbaa !26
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
  %5 = load ptr, ptr @stdout_buffer, align 8, !tbaa !19
  %6 = icmp eq ptr %5, null
  br i1 %6, label %7, label %18

7:                                                ; preds = %1
  %8 = tail call dereferenceable_or_null(32) ptr @malloc(i64 noundef 32) #12
  %9 = icmp eq ptr %8, null
  br i1 %9, label %10, label %11

10:                                               ; preds = %7
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.23)
  unreachable

11:                                               ; preds = %7
  store <2 x i64> <i64 8192, i64 0>, ptr %8, align 8, !tbaa !20
  %12 = getelementptr inbounds nuw i8, ptr %8, i64 24
  store i32 1, ptr %12, align 8, !tbaa !22
  %13 = tail call dereferenceable_or_null(8192) ptr @malloc(i64 noundef 8192) #12
  %14 = getelementptr inbounds nuw i8, ptr %8, i64 16
  store ptr %13, ptr %14, align 8, !tbaa !25
  %15 = icmp eq ptr %13, null
  br i1 %15, label %16, label %17

16:                                               ; preds = %11
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.23)
  unreachable

17:                                               ; preds = %11
  store ptr %8, ptr @stdout_buffer, align 8, !tbaa !19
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
  %26 = load i64, ptr %25, align 8, !tbaa !26
  br label %.loopexit10

27:                                               ; preds = %18
  %28 = ashr exact i64 %20, 32
  %29 = getelementptr inbounds nuw i8, ptr %19, i64 8
  %30 = getelementptr inbounds nuw i8, ptr %19, i64 16
  %31 = getelementptr inbounds nuw i8, ptr %19, i64 24
  %32 = load i64, ptr %29, align 8, !tbaa !26
  br label %33

33:                                               ; preds = %27, %49
  %34 = phi i64 [ %57, %49 ], [ %32, %27 ]
  %35 = phi i64 [ %59, %49 ], [ %28, %27 ]
  %36 = phi ptr [ %58, %49 ], [ %4, %27 ]
  %37 = load i64, ptr %19, align 8, !tbaa !27
  %38 = icmp eq i64 %34, %37
  %39 = load ptr, ptr %30, align 8, !tbaa !25
  br i1 %38, label %40, label %49

40:                                               ; preds = %33
  %41 = icmp eq ptr %39, null
  %42 = icmp eq i64 %34, 0
  %43 = or i1 %42, %41
  br i1 %43, label %49, label %44

44:                                               ; preds = %40
  %45 = load i32, ptr %31, align 8, !tbaa !22
  %46 = tail call i64 @"\01_write"(i32 noundef %45, ptr noundef nonnull %39, i64 noundef %34) #13
  store i64 0, ptr %29, align 8, !tbaa !26
  %47 = load i64, ptr %19, align 8, !tbaa !27
  %48 = load ptr, ptr %30, align 8, !tbaa !25
  br label %49

49:                                               ; preds = %44, %40, %33
  %50 = phi ptr [ %48, %44 ], [ %39, %40 ], [ %39, %33 ]
  %51 = phi i64 [ 0, %44 ], [ %34, %40 ], [ %34, %33 ]
  %52 = phi i64 [ %47, %44 ], [ %34, %40 ], [ %37, %33 ]
  %53 = sub i64 %52, %51
  %54 = tail call i64 @llvm.umin.i64(i64 %35, i64 %53)
  %55 = getelementptr inbounds nuw i8, ptr %50, i64 %51
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef align 1 %55, ptr noundef align 1 %36, i64 noundef %54, i1 noundef false) #13
  %56 = load i64, ptr %29, align 8, !tbaa !26
  %57 = add i64 %56, %54
  store i64 %57, ptr %29, align 8, !tbaa !26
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
  %68 = load i64, ptr %19, align 8, !tbaa !27
  %69 = icmp eq i64 %66, %68
  %70 = load ptr, ptr %63, align 8, !tbaa !25
  br i1 %69, label %75, label %.thread

.thread:                                          ; preds = %65
  %71 = getelementptr inbounds nuw i8, ptr %70, i64 %66
  %72 = load i8, ptr %67, align 1
  store i8 %72, ptr %71, align 1
  %73 = load i64, ptr %62, align 8, !tbaa !26
  %74 = add i64 %73, 1
  store i64 %74, ptr %62, align 8, !tbaa !26
  br label %.loopexit

75:                                               ; preds = %65
  %76 = icmp eq ptr %70, null
  %77 = icmp eq i64 %66, 0
  %78 = or i1 %77, %76
  br i1 %78, label %86, label %79

79:                                               ; preds = %75
  %80 = load i32, ptr %64, align 8, !tbaa !22
  %81 = tail call i64 @"\01_write"(i32 noundef %80, ptr noundef nonnull %70, i64 noundef %66) #13
  store i64 0, ptr %62, align 8, !tbaa !26
  %82 = load i64, ptr %19, align 8, !tbaa !27
  %83 = load ptr, ptr %63, align 8, !tbaa !25
  %84 = icmp ne i64 %82, 0
  %85 = zext i1 %84 to i64
  br label %86

86:                                               ; preds = %79, %75
  %87 = phi ptr [ %83, %79 ], [ %70, %75 ]
  %88 = phi i64 [ 0, %79 ], [ %66, %75 ]
  %89 = phi i64 [ %85, %79 ], [ 0, %75 ]
  %90 = getelementptr inbounds nuw i8, ptr %87, i64 %88
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef align 1 %90, ptr noundef align 1 %67, i64 noundef %89, i1 noundef false) #13
  %91 = load i64, ptr %62, align 8, !tbaa !26
  %92 = add i64 %91, %89
  store i64 %92, ptr %62, align 8, !tbaa !26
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
  store i8 45, ptr %3, align 1, !tbaa !18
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
  store i8 %19, ptr %21, align 1, !tbaa !18
  %22 = icmp ult i32 %13, 10
  br i1 %22, label %23, label %12, !llvm.loop !28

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
  %42 = load <16 x i8>, ptr %38, align 1, !tbaa !18
  %43 = load <16 x i8>, ptr %39, align 1, !tbaa !18
  %44 = load <16 x i8>, ptr %40, align 1, !tbaa !18
  %45 = load <16 x i8>, ptr %41, align 1, !tbaa !18
  %46 = shufflevector <16 x i8> %42, <16 x i8> poison, <16 x i32> <i32 15, i32 14, i32 13, i32 12, i32 11, i32 10, i32 9, i32 8, i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %47 = shufflevector <16 x i8> %43, <16 x i8> poison, <16 x i32> <i32 15, i32 14, i32 13, i32 12, i32 11, i32 10, i32 9, i32 8, i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %48 = shufflevector <16 x i8> %44, <16 x i8> poison, <16 x i32> <i32 15, i32 14, i32 13, i32 12, i32 11, i32 10, i32 9, i32 8, i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %49 = shufflevector <16 x i8> %45, <16 x i8> poison, <16 x i32> <i32 15, i32 14, i32 13, i32 12, i32 11, i32 10, i32 9, i32 8, i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %50 = getelementptr inbounds nuw i8, ptr %9, i64 %35
  %51 = getelementptr inbounds nuw i8, ptr %50, i64 16
  %52 = getelementptr inbounds nuw i8, ptr %50, i64 32
  %53 = getelementptr inbounds nuw i8, ptr %50, i64 48
  store <16 x i8> %46, ptr %50, align 1, !tbaa !18
  store <16 x i8> %47, ptr %51, align 1, !tbaa !18
  store <16 x i8> %48, ptr %52, align 1, !tbaa !18
  store <16 x i8> %49, ptr %53, align 1, !tbaa !18
  %54 = add nuw i64 %35, 64
  %55 = icmp eq i64 %54, %33
  br i1 %55, label %56, label %34, !llvm.loop !30

56:                                               ; preds = %34
  %57 = or disjoint i64 %33, %10
  %58 = icmp eq i64 %20, %33
  br i1 %58, label %.loopexit, label %59

59:                                               ; preds = %56
  %60 = and i64 %20, 63
  %61 = and i64 %20, 56
  %62 = icmp eq i64 %61, 0
  br i1 %62, label %.preheader, label %63, !prof !31

63:                                               ; preds = %30, %59
  %64 = phi i64 [ %33, %59 ], [ 0, %30 ]
  %65 = and i64 %20, -8
  br label %66

66:                                               ; preds = %66, %63
  %67 = phi i64 [ %64, %63 ], [ %74, %66 ]
  %68 = sub i64 %14, %67
  %69 = getelementptr inbounds nuw i8, ptr %2, i64 %68
  %70 = getelementptr inbounds i8, ptr %69, i64 -7
  %71 = load <8 x i8>, ptr %70, align 1, !tbaa !18
  %72 = shufflevector <8 x i8> %71, <8 x i8> poison, <8 x i32> <i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %73 = getelementptr inbounds nuw i8, ptr %9, i64 %67
  store <8 x i8> %72, ptr %73, align 1, !tbaa !18
  %74 = add nuw i64 %67, 8
  %75 = icmp eq i64 %74, %65
  br i1 %75, label %76, label %66, !llvm.loop !32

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
  %85 = load i8, ptr %84, align 1, !tbaa !18
  %86 = add i64 %82, 1
  %87 = getelementptr inbounds nuw i8, ptr %3, i64 %82
  store i8 %85, ptr %87, align 1, !tbaa !18
  %88 = icmp eq i64 %83, 0
  br i1 %88, label %.loopexit, label %80, !llvm.loop !33

.loopexit:                                        ; preds = %80, %56, %76, %26, %23
  %89 = phi i64 [ 0, %23 ], [ %10, %26 ], [ %78, %76 ], [ %57, %56 ], [ %86, %80 ]
  call void @llvm.lifetime.end.p0(ptr nonnull %2) #13
  %90 = add i64 %89, 1
  %91 = tail call ptr @malloc(i64 noundef %90) #12
  %92 = icmp eq ptr %91, null
  br i1 %92, label %93, label %94

93:                                               ; preds = %.loopexit
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.23)
  unreachable

94:                                               ; preds = %.loopexit
  call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %91, ptr noundef nonnull align 1 %3, i64 noundef %89, i1 noundef false) #13
  %95 = getelementptr inbounds nuw i8, ptr %91, i64 %89
  store i8 0, ptr %95, align 1, !tbaa !18
  call void @llvm.lifetime.end.p0(ptr nonnull %3) #13
  %96 = and i64 %89, 4294967295
  %97 = insertvalue [2 x i64] poison, i64 %96, 0
  %98 = ptrtoint ptr %91 to i64
  %99 = insertvalue [2 x i64] %97, i64 %98, 1
  ret [2 x i64] %99
}

; Function Attrs: nofree noreturn
declare void @exit(i32 noundef) local_unnamed_addr #10

; Function Attrs: nofree nounwind
declare noundef i32 @fprintf(ptr noundef captures(none), ptr noundef readonly captures(none), ...) local_unnamed_addr #11

; Function Attrs: nofree nounwind
declare noundef i32 @fflush(ptr noundef captures(none)) local_unnamed_addr #11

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
attributes #12 = { allocsize(0) }
attributes #13 = { nounwind }
attributes #14 = { cold noreturn nounwind }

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
!13 = !{!3, !3, i64 0}
!14 = distinct !{!14, !15, !16}
!15 = !{!"llvm.loop.isvectorized", i32 1}
!16 = !{!"llvm.loop.unroll.runtime.disable"}
!17 = distinct !{!17, !15}
!18 = !{!4, !4, i64 0}
!19 = !{!12, !12, i64 0}
!20 = !{!21, !21, i64 0}
!21 = !{!"long", !4, i64 0}
!22 = !{!23, !3, i64 24}
!23 = !{!"", !21, i64 0, !21, i64 8, !24, i64 16, !3, i64 24}
!24 = !{!"p1 omnipotent char", !12, i64 0}
!25 = !{!23, !24, i64 16}
!26 = !{!23, !21, i64 8}
!27 = !{!23, !21, i64 0}
!28 = distinct !{!28, !29}
!29 = !{!"llvm.loop.mustprogress"}
!30 = distinct !{!30, !29, !15, !16}
!31 = !{!"branch_weights", i32 8, i32 56}
!32 = distinct !{!32, !29, !15, !16}
!33 = distinct !{!33, !29, !16, !15}
