; ModuleID = 'MatMul_opt.bc'
source_filename = "llvm-link"
target datalayout = "e-m:o-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-n32:64-S128-Fn32"
target triple = "arm64-apple-macosx26.0.0"

%struct.iovec = type { ptr, i64 }

@str.0 = private unnamed_addr constant [16 x i8] c"Trace Checksum: ", align 1
@.str.1 = private unnamed_addr constant [2 x i8] c"\0A\00", align 1
@.str.30 = private unnamed_addr constant [8 x i8] c"panic: \00", align 1
@.str.31 = private unnamed_addr constant [14 x i8] c"out of memory\00", align 1
@stdout_buffer = internal unnamed_addr global ptr null, align 8
@.str.32 = private unnamed_addr constant [27 x i8] c"length exceeds Int32 range\00", align 1

; Function Attrs: nounwind
define noundef i32 @main(i32 %0, ptr nofree readnone captures(none) %1) local_unnamed_addr #0 {
entry:
  %2 = alloca [2 x %struct.iovec], align 8
  %3 = alloca [10 x i8], align 1
  %4 = alloca [12 x i8], align 1
  %5 = tail call dereferenceable_or_null(1000000) ptr @malloc(i64 noundef 1000000) #10
  %6 = icmp eq ptr %5, null
  br i1 %6, label %9, label %visit.i.i.preheader.i

visit.i.i.preheader.i:                            ; preds = %entry
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 4 dereferenceable(1000000) %5, i8 0, i64 1000000, i1 false)
  %7 = tail call dereferenceable_or_null(1000000) ptr @malloc(i64 noundef 1000000) #10
  %8 = icmp eq ptr %7, null
  br i1 %8, label %12, label %visit.i.i1.preheader.i

9:                                                ; preds = %entry
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

visit.i.i1.preheader.i:                           ; preds = %visit.i.i.preheader.i
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 4 dereferenceable(1000000) %7, i8 0, i64 1000000, i1 false)
  %10 = tail call dereferenceable_or_null(1000000) ptr @malloc(i64 noundef 1000000) #10
  %11 = icmp eq ptr %10, null
  br i1 %11, label %13, label %visit.i.i8.preheader.i

12:                                               ; preds = %visit.i.i.preheader.i
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

visit.i.i8.preheader.i:                           ; preds = %visit.i.i1.preheader.i
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 4 dereferenceable(1000000) %10, i8 0, i64 1000000, i1 false)
  br label %tailrec.then.9.i.i.i

13:                                               ; preds = %visit.i.i1.preheader.i
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

tailrec.then.9.i.i.i:                             ; preds = %tailrec.then.9.i.i.i, %visit.i.i8.preheader.i
  %indvars.iv.i.i15.i = phi i64 [ %indvars.iv.next.i.i16.i, %tailrec.then.9.i.i.i ], [ 0, %visit.i.i8.preheader.i ]
  %14 = phi i32 [ %17, %tailrec.then.9.i.i.i ], [ 42, %visit.i.i8.preheader.i ]
  %15 = mul nuw nsw i32 %14, 25173
  %16 = add nuw nsw i32 %15, 13849
  %17 = and i32 %16, 65535
  %18 = urem i32 %17, 100
  %19 = add nsw i32 %18, -50
  %slot.i.i.i.i = getelementptr inbounds nuw [4 x i8], ptr %5, i64 %indvars.iv.i.i15.i
  store i32 %19, ptr %slot.i.i.i.i, align 4
  %indvars.iv.next.i.i16.i = add nuw nsw i64 %indvars.iv.i.i15.i, 1
  %exitcond.not.i.i17.i = icmp eq i64 %indvars.iv.next.i.i16.i, 250000
  br i1 %exitcond.not.i.i17.i, label %tailrec.then.9.i.i18.i, label %tailrec.then.9.i.i.i

tailrec.then.9.i.i18.i:                           ; preds = %tailrec.then.9.i.i.i, %tailrec.then.9.i.i18.i
  %indvars.iv.i.i19.i = phi i64 [ %indvars.iv.next.i.i21.i, %tailrec.then.9.i.i18.i ], [ 0, %tailrec.then.9.i.i.i ]
  %20 = phi i32 [ %23, %tailrec.then.9.i.i18.i ], [ 1337, %tailrec.then.9.i.i.i ]
  %21 = mul nuw nsw i32 %20, 25173
  %22 = add nuw nsw i32 %21, 13849
  %23 = and i32 %22, 65535
  %24 = urem i32 %23, 100
  %25 = add nsw i32 %24, -50
  %slot.i.i.i20.i = getelementptr inbounds nuw [4 x i8], ptr %7, i64 %indvars.iv.i.i19.i
  store i32 %25, ptr %slot.i.i.i20.i, align 4
  %indvars.iv.next.i.i21.i = add nuw nsw i64 %indvars.iv.i.i19.i, 1
  %exitcond.not.i.i22.i = icmp eq i64 %indvars.iv.next.i.i21.i, 250000
  br i1 %exitcond.not.i.i22.i, label %tailrec.then.11.i.i.i, label %tailrec.then.9.i.i18.i

tailrec.then.11.i.i.i:                            ; preds = %tailrec.then.9.i.i18.i, %matmul_mat_mul_j.exit.i.i.i
  %26 = phi i32 [ %55, %matmul_mat_mul_j.exit.i.i.i ], [ 0, %tailrec.then.9.i.i18.i ]
  %27 = mul nuw nsw i32 %26, 500
  br label %tailrec.then.13.i.i.i.i

tailrec.then.13.i.i.i.i:                          ; preds = %matmul_mat_mul_k.exit.i.i.i.i, %tailrec.then.11.i.i.i
  %indvars.iv.i.i.i.i = phi i64 [ 0, %tailrec.then.11.i.i.i ], [ %indvars.iv.next.i.i.i.i, %matmul_mat_mul_k.exit.i.i.i.i ]
  %invariant.gep.i.i.i.i = getelementptr [4 x i8], ptr %7, i64 %indvars.iv.i.i.i.i
  br label %tailrec.then.15.i.i.i.i.i

tailrec.then.15.i.i.i.i.i:                        ; preds = %tailrec.then.15.i.i.i.i.i, %tailrec.then.13.i.i.i.i
  %indvars.iv.i.i.i.i.i = phi i64 [ 0, %tailrec.then.13.i.i.i.i ], [ %indvars.iv.next.i.i.i.i.i.3, %tailrec.then.15.i.i.i.i.i ]
  %28 = phi i32 [ 0, %tailrec.then.13.i.i.i.i ], [ %41, %tailrec.then.15.i.i.i.i.i ]
  %29 = phi i32 [ 0, %tailrec.then.13.i.i.i.i ], [ %46, %tailrec.then.15.i.i.i.i.i ]
  %30 = phi i32 [ 0, %tailrec.then.13.i.i.i.i ], [ %51, %tailrec.then.15.i.i.i.i.i ]
  %31 = phi i32 [ 0, %tailrec.then.13.i.i.i.i ], [ %36, %tailrec.then.15.i.i.i.i.i ]
  %32 = trunc nuw nsw i64 %indvars.iv.i.i.i.i.i to i32
  %33 = add nuw nsw i32 %27, %32
  %34 = sext i32 %33 to i64
  %slot.i.i.i.i.i.i = getelementptr inbounds [4 x i8], ptr %5, i64 %34
  %old.i.i.i.i.i.i = load i32, ptr %slot.i.i.i.i.i.i, align 4
  %.idx.i.i.i.i.i = mul nuw nsw i64 %indvars.iv.i.i.i.i.i, 2000
  %gep.i.i.i.i = getelementptr i8, ptr %invariant.gep.i.i.i.i, i64 %.idx.i.i.i.i.i
  %old.i4.i.i.i.i.i = load i32, ptr %gep.i.i.i.i, align 4
  %indvars.iv.next.i.i.i.i.i = or disjoint i64 %indvars.iv.i.i.i.i.i, 1
  %35 = mul i32 %old.i4.i.i.i.i.i, %old.i.i.i.i.i.i
  %36 = add i32 %35, %31
  %37 = trunc nuw nsw i64 %indvars.iv.next.i.i.i.i.i to i32
  %38 = add nuw nsw i32 %27, %37
  %39 = sext i32 %38 to i64
  %slot.i.i.i.i.i.i.1 = getelementptr inbounds [4 x i8], ptr %5, i64 %39
  %old.i.i.i.i.i.i.1 = load i32, ptr %slot.i.i.i.i.i.i.1, align 4
  %.idx.i.i.i.i.i.1 = mul nuw nsw i64 %indvars.iv.next.i.i.i.i.i, 2000
  %gep.i.i.i.i.1 = getelementptr i8, ptr %invariant.gep.i.i.i.i, i64 %.idx.i.i.i.i.i.1
  %old.i4.i.i.i.i.i.1 = load i32, ptr %gep.i.i.i.i.1, align 4
  %indvars.iv.next.i.i.i.i.i.1 = or disjoint i64 %indvars.iv.i.i.i.i.i, 2
  %40 = mul i32 %old.i4.i.i.i.i.i.1, %old.i.i.i.i.i.i.1
  %41 = add i32 %40, %28
  %42 = trunc nuw nsw i64 %indvars.iv.next.i.i.i.i.i.1 to i32
  %43 = add nuw nsw i32 %27, %42
  %44 = sext i32 %43 to i64
  %slot.i.i.i.i.i.i.2 = getelementptr inbounds [4 x i8], ptr %5, i64 %44
  %old.i.i.i.i.i.i.2 = load i32, ptr %slot.i.i.i.i.i.i.2, align 4
  %.idx.i.i.i.i.i.2 = mul nuw nsw i64 %indvars.iv.next.i.i.i.i.i.1, 2000
  %gep.i.i.i.i.2 = getelementptr i8, ptr %invariant.gep.i.i.i.i, i64 %.idx.i.i.i.i.i.2
  %old.i4.i.i.i.i.i.2 = load i32, ptr %gep.i.i.i.i.2, align 4
  %indvars.iv.next.i.i.i.i.i.2 = or disjoint i64 %indvars.iv.i.i.i.i.i, 3
  %45 = mul i32 %old.i4.i.i.i.i.i.2, %old.i.i.i.i.i.i.2
  %46 = add i32 %45, %29
  %47 = trunc nuw nsw i64 %indvars.iv.next.i.i.i.i.i.2 to i32
  %48 = add nuw nsw i32 %27, %47
  %49 = sext i32 %48 to i64
  %slot.i.i.i.i.i.i.3 = getelementptr inbounds [4 x i8], ptr %5, i64 %49
  %old.i.i.i.i.i.i.3 = load i32, ptr %slot.i.i.i.i.i.i.3, align 4
  %.idx.i.i.i.i.i.3 = mul nuw nsw i64 %indvars.iv.next.i.i.i.i.i.2, 2000
  %gep.i.i.i.i.3 = getelementptr i8, ptr %invariant.gep.i.i.i.i, i64 %.idx.i.i.i.i.i.3
  %old.i4.i.i.i.i.i.3 = load i32, ptr %gep.i.i.i.i.3, align 4
  %indvars.iv.next.i.i.i.i.i.3 = add nuw nsw i64 %indvars.iv.i.i.i.i.i, 4
  %50 = mul i32 %old.i4.i.i.i.i.i.3, %old.i.i.i.i.i.i.3
  %51 = add i32 %50, %30
  %exitcond.not.i.i.i.i.i.3 = icmp eq i64 %indvars.iv.next.i.i.i.i.i.3, 500
  br i1 %exitcond.not.i.i.i.i.i.3, label %matmul_mat_mul_k.exit.i.i.i.i, label %tailrec.then.15.i.i.i.i.i

matmul_mat_mul_k.exit.i.i.i.i:                    ; preds = %tailrec.then.15.i.i.i.i.i
  %bin.rdx = add i32 %41, %36
  %bin.rdx30 = add i32 %46, %bin.rdx
  %bin.rdx31 = add i32 %51, %bin.rdx30
  %52 = trunc nuw nsw i64 %indvars.iv.i.i.i.i to i32
  %53 = add nuw nsw i32 %27, %52
  %54 = sext i32 %53 to i64
  %slot.i.i.i.i.i = getelementptr inbounds [4 x i8], ptr %10, i64 %54
  store i32 %bin.rdx31, ptr %slot.i.i.i.i.i, align 4
  %indvars.iv.next.i.i.i.i = add nuw nsw i64 %indvars.iv.i.i.i.i, 1
  %exitcond.not.i.i.i.i = icmp eq i64 %indvars.iv.next.i.i.i.i, 500
  br i1 %exitcond.not.i.i.i.i, label %matmul_mat_mul_j.exit.i.i.i, label %tailrec.then.13.i.i.i.i

matmul_mat_mul_j.exit.i.i.i:                      ; preds = %matmul_mat_mul_k.exit.i.i.i.i
  %55 = add nuw nsw i32 %26, 1
  %exitcond.not.i.i24.i = icmp eq i32 %55, 500
  br i1 %exitcond.not.i.i24.i, label %tailrec.then.9.i.i25.i, label %tailrec.then.11.i.i.i

tailrec.then.9.i.i25.i:                           ; preds = %matmul_mat_mul_j.exit.i.i.i, %tailrec.then.9.i.i25.i
  %indvars.iv.i.i26.i = phi i64 [ %indvars.iv.next.i.i28.i.3, %tailrec.then.9.i.i25.i ], [ 0, %matmul_mat_mul_j.exit.i.i.i ]
  %56 = phi i32 [ %63, %tailrec.then.9.i.i25.i ], [ 0, %matmul_mat_mul_j.exit.i.i.i ]
  %57 = phi i32 [ %66, %tailrec.then.9.i.i25.i ], [ 0, %matmul_mat_mul_j.exit.i.i.i ]
  %58 = phi i32 [ %69, %tailrec.then.9.i.i25.i ], [ 0, %matmul_mat_mul_j.exit.i.i.i ]
  %59 = phi i32 [ %60, %tailrec.then.9.i.i25.i ], [ 0, %matmul_mat_mul_j.exit.i.i.i ]
  %slot.i.idx.i.i.i = mul nuw nsw i64 %indvars.iv.i.i26.i, 2004
  %slot.i.i.i27.i = getelementptr inbounds nuw i8, ptr %10, i64 %slot.i.idx.i.i.i
  %old.i.i.i.i = load i32, ptr %slot.i.i.i27.i, align 4
  %60 = add i32 %old.i.i.i.i, %59
  %61 = mul nuw i64 %indvars.iv.i.i26.i, 2004
  %62 = getelementptr inbounds nuw i8, ptr %10, i64 %61
  %slot.i.i.i27.i.1 = getelementptr inbounds nuw i8, ptr %62, i64 2004
  %old.i.i.i.i.1 = load i32, ptr %slot.i.i.i27.i.1, align 4
  %63 = add i32 %old.i.i.i.i.1, %56
  %64 = mul nuw i64 %indvars.iv.i.i26.i, 2004
  %65 = getelementptr inbounds nuw i8, ptr %10, i64 %64
  %slot.i.i.i27.i.2 = getelementptr inbounds nuw i8, ptr %65, i64 4008
  %old.i.i.i.i.2 = load i32, ptr %slot.i.i.i27.i.2, align 4
  %66 = add i32 %old.i.i.i.i.2, %57
  %67 = mul nuw i64 %indvars.iv.i.i26.i, 2004
  %68 = getelementptr inbounds nuw i8, ptr %10, i64 %67
  %slot.i.i.i27.i.3 = getelementptr inbounds nuw i8, ptr %68, i64 6012
  %old.i.i.i.i.3 = load i32, ptr %slot.i.i.i27.i.3, align 4
  %indvars.iv.next.i.i28.i.3 = add nuw nsw i64 %indvars.iv.i.i26.i, 4
  %69 = add i32 %old.i.i.i.i.3, %58
  %exitcond.not.i.i29.i.3 = icmp eq i64 %indvars.iv.next.i.i28.i.3, 500
  br i1 %exitcond.not.i.i29.i.3, label %matmul_trace.exit.i, label %tailrec.then.9.i.i25.i

matmul_trace.exit.i:                              ; preds = %tailrec.then.9.i.i25.i
  %bin.rdx36 = add i32 %63, %60
  %bin.rdx37 = add i32 %66, %bin.rdx36
  %bin.rdx38 = add i32 %69, %bin.rdx37
  call void @llvm.lifetime.start.p0(ptr nonnull %4) #11
  call void @llvm.lifetime.start.p0(ptr nonnull %3) #11
  %70 = icmp slt i32 %bin.rdx38, 0
  br i1 %70, label %71, label %73

71:                                               ; preds = %matmul_trace.exit.i
  store i8 45, ptr %4, align 1, !tbaa !10
  %72 = sub i32 0, %bin.rdx38
  br label %73

73:                                               ; preds = %71, %matmul_trace.exit.i
  %74 = phi i64 [ 1, %71 ], [ 0, %matmul_trace.exit.i ]
  %75 = phi i32 [ %72, %71 ], [ %bin.rdx38, %matmul_trace.exit.i ]
  br label %76

76:                                               ; preds = %76, %73
  %77 = phi i32 [ %75, %73 ], [ %79, %76 ]
  %78 = phi i64 [ 0, %73 ], [ %84, %76 ]
  %79 = udiv i32 %77, 10
  %80 = mul i32 %79, 246
  %81 = add i32 %80, %77
  %82 = trunc i32 %81 to i8
  %83 = add i8 %82, 48
  %84 = add i64 %78, 1
  %85 = getelementptr inbounds nuw i8, ptr %3, i64 %78
  store i8 %83, ptr %85, align 1, !tbaa !10
  %86 = icmp ult i32 %77, 10
  br i1 %86, label %87, label %76, !llvm.loop !11

87:                                               ; preds = %76
  %88 = add i64 %84, %74
  %89 = icmp ugt i64 %88, 11
  br i1 %89, label %.loopexit.i.i.i, label %90

90:                                               ; preds = %87
  %91 = icmp eq i64 %84, 0
  br i1 %91, label %.loopexit.i.i.i, label %.preheader.i.i.i

.preheader.i.i.i:                                 ; preds = %90, %.preheader.i.i.i
  %92 = phi i64 [ %94, %.preheader.i.i.i ], [ %84, %90 ]
  %93 = phi i64 [ %97, %.preheader.i.i.i ], [ %74, %90 ]
  %94 = add i64 %92, -1
  %95 = getelementptr inbounds nuw i8, ptr %3, i64 %94
  %96 = load i8, ptr %95, align 1, !tbaa !10
  %97 = add i64 %93, 1
  %98 = getelementptr inbounds nuw i8, ptr %4, i64 %93
  store i8 %96, ptr %98, align 1, !tbaa !10
  %99 = icmp eq i64 %94, 0
  br i1 %99, label %.loopexit.i.i.i, label %.preheader.i.i.i, !llvm.loop !14

.loopexit.i.i.i:                                  ; preds = %.preheader.i.i.i, %90, %87
  %100 = phi i64 [ 0, %87 ], [ %74, %90 ], [ %97, %.preheader.i.i.i ]
  call void @llvm.lifetime.end.p0(ptr nonnull %3) #11
  %101 = add i64 %100, 1
  %102 = tail call ptr @malloc(i64 noundef %101) #10
  %103 = icmp eq ptr %102, null
  br i1 %103, label %104, label %matmul__anon_144.exit.i

104:                                              ; preds = %.loopexit.i.i.i
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

matmul__anon_144.exit.i:                          ; preds = %.loopexit.i.i.i
  call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %102, ptr noundef nonnull align 1 %4, i64 noundef %100, i1 noundef false) #11
  %105 = getelementptr inbounds nuw i8, ptr %102, i64 %100
  store i8 0, ptr %105, align 1, !tbaa !10
  call void @llvm.lifetime.end.p0(ptr nonnull %4) #11
  %sext.i = shl i64 %100, 32
  %106 = ashr exact i64 %sext.i, 32
  %107 = add nsw i64 %106, 16
  %108 = icmp ugt i64 %107, 2147483647
  br i1 %108, label %109, label %110

109:                                              ; preds = %matmul__anon_144.exit.i
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.32)
  unreachable

110:                                              ; preds = %matmul__anon_144.exit.i
  %111 = add nsw i64 %106, 17
  %112 = tail call ptr @malloc(i64 noundef %111) #10
  %113 = icmp eq ptr %112, null
  br i1 %113, label %114, label %matmul_op.plus_plus.2.exit.i

114:                                              ; preds = %110
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

matmul_op.plus_plus.2.exit.i:                     ; preds = %110
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 dereferenceable(16) %112, ptr noundef nonnull align 1 dereferenceable(16) @str.0, i64 noundef 16, i1 noundef false) #11
  %115 = getelementptr inbounds nuw i8, ptr %112, i64 16
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %115, ptr noundef nonnull align 1 %102, i64 noundef %106, i1 noundef false) #11
  %116 = getelementptr inbounds nuw i8, ptr %112, i64 %107
  store i8 0, ptr %116, align 1, !tbaa !10
  tail call void @free(ptr noundef %102)
  %117 = load ptr, ptr @stdout_buffer, align 8, !tbaa !15
  %118 = icmp eq ptr %117, null
  br i1 %118, label %119, label %131

119:                                              ; preds = %matmul_op.plus_plus.2.exit.i
  %120 = tail call dereferenceable_or_null(32) ptr @malloc(i64 noundef 32) #10
  %121 = icmp eq ptr %120, null
  br i1 %121, label %122, label %123

122:                                              ; preds = %119
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

123:                                              ; preds = %119
  store i64 8192, ptr %120, align 8, !tbaa !17
  %124 = getelementptr inbounds nuw i8, ptr %120, i64 8
  store i64 0, ptr %124, align 8, !tbaa !21
  %125 = getelementptr inbounds nuw i8, ptr %120, i64 24
  store i32 1, ptr %125, align 8, !tbaa !22
  %126 = tail call dereferenceable_or_null(8192) ptr @malloc(i64 noundef 8192) #10
  %127 = getelementptr inbounds nuw i8, ptr %120, i64 16
  store ptr %126, ptr %127, align 8, !tbaa !23
  %128 = icmp eq ptr %126, null
  br i1 %128, label %129, label %130

129:                                              ; preds = %123
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

130:                                              ; preds = %123
  store ptr %120, ptr @stdout_buffer, align 8, !tbaa !15
  br label %131

131:                                              ; preds = %130, %matmul_op.plus_plus.2.exit.i
  %132 = load ptr, ptr @stdout_buffer, align 8, !tbaa !15
  %133 = icmp eq ptr %132, null
  br i1 %133, label %191, label %134

134:                                              ; preds = %131
  %.not.i = icmp eq i64 %107, 0
  br i1 %.not.i, label %.loopexit8.i.i.i, label %135

135:                                              ; preds = %134
  %136 = getelementptr inbounds nuw i8, ptr %132, i64 8
  %137 = getelementptr inbounds nuw i8, ptr %132, i64 16
  %138 = getelementptr inbounds nuw i8, ptr %132, i64 24
  br label %139

139:                                              ; preds = %153, %135
  %140 = phi i64 [ %163, %153 ], [ %107, %135 ]
  %141 = phi ptr [ %162, %153 ], [ %112, %135 ]
  %142 = load i64, ptr %136, align 8, !tbaa !21
  %143 = load i64, ptr %132, align 8, !tbaa !17
  %144 = icmp eq i64 %142, %143
  br i1 %144, label %145, label %153

145:                                              ; preds = %139
  %146 = load ptr, ptr %137, align 8, !tbaa !23
  %147 = icmp eq ptr %146, null
  %148 = icmp eq i64 %142, 0
  %149 = or i1 %148, %147
  br i1 %149, label %153, label %150

150:                                              ; preds = %145
  %151 = load i32, ptr %138, align 8, !tbaa !22
  %152 = tail call i64 @"\01_write"(i32 noundef %151, ptr noundef nonnull %146, i64 noundef %142) #11
  store i64 0, ptr %136, align 8, !tbaa !21
  br label %153

153:                                              ; preds = %150, %145, %139
  %154 = load i64, ptr %132, align 8, !tbaa !17
  %155 = load i64, ptr %136, align 8, !tbaa !21
  %156 = sub i64 %154, %155
  %157 = tail call i64 @llvm.umin.i64(i64 %140, i64 %156)
  %158 = load ptr, ptr %137, align 8, !tbaa !23
  %159 = getelementptr inbounds nuw i8, ptr %158, i64 %155
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef align 1 %159, ptr noundef align 1 %141, i64 noundef %157, i1 noundef false) #11
  %160 = load i64, ptr %136, align 8, !tbaa !21
  %161 = add i64 %160, %157
  store i64 %161, ptr %136, align 8, !tbaa !21
  %162 = getelementptr inbounds nuw i8, ptr %141, i64 %157
  %163 = sub i64 %140, %157
  %164 = icmp eq i64 %163, 0
  br i1 %164, label %.loopexit8.i.i.i, label %139

.loopexit8.i.i.i:                                 ; preds = %153, %134
  %165 = getelementptr inbounds nuw i8, ptr %132, i64 8
  %166 = getelementptr inbounds nuw i8, ptr %132, i64 16
  %167 = getelementptr inbounds nuw i8, ptr %132, i64 24
  br label %168

168:                                              ; preds = %181, %.loopexit8.i.i.i
  %169 = phi ptr [ @.str.1, %.loopexit8.i.i.i ], [ %190, %181 ]
  %170 = load i64, ptr %165, align 8, !tbaa !21
  %171 = load i64, ptr %132, align 8, !tbaa !17
  %172 = icmp eq i64 %170, %171
  br i1 %172, label %173, label %181

173:                                              ; preds = %168
  %174 = load ptr, ptr %166, align 8, !tbaa !23
  %175 = icmp eq ptr %174, null
  %176 = icmp eq i64 %170, 0
  %177 = or i1 %176, %175
  br i1 %177, label %181, label %178

178:                                              ; preds = %173
  %179 = load i32, ptr %167, align 8, !tbaa !22
  %180 = tail call i64 @"\01_write"(i32 noundef %179, ptr noundef nonnull %174, i64 noundef %170) #11
  store i64 0, ptr %165, align 8, !tbaa !21
  br label %181

181:                                              ; preds = %178, %173, %168
  %182 = load i64, ptr %132, align 8, !tbaa !17
  %183 = load i64, ptr %165, align 8, !tbaa !21
  %184 = icmp ne i64 %182, %183
  %185 = zext i1 %184 to i64
  %186 = load ptr, ptr %166, align 8, !tbaa !23
  %187 = getelementptr inbounds nuw i8, ptr %186, i64 %183
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef align 1 %187, ptr noundef align 1 %169, i64 noundef %185, i1 noundef false) #11
  %188 = load i64, ptr %165, align 8, !tbaa !21
  %189 = add i64 %188, %185
  store i64 %189, ptr %165, align 8, !tbaa !21
  %190 = getelementptr inbounds nuw i8, ptr %169, i64 %185
  br i1 %184, label %matmul_main.exit, label %168

191:                                              ; preds = %131
  call void @llvm.lifetime.start.p0(ptr nonnull %2) #11
  store ptr %112, ptr %2, align 8, !tbaa !24
  %192 = getelementptr inbounds nuw i8, ptr %2, i64 8
  store i64 %107, ptr %192, align 8, !tbaa !26
  %193 = getelementptr inbounds nuw i8, ptr %2, i64 16
  store ptr @.str.1, ptr %193, align 8, !tbaa !24
  %194 = getelementptr inbounds nuw i8, ptr %2, i64 24
  store i64 1, ptr %194, align 8, !tbaa !26
  %195 = call i64 @"\01_writev"(i32 noundef 1, ptr noundef nonnull %2, i32 noundef 2) #11
  call void @llvm.lifetime.end.p0(ptr nonnull %2) #11
  br label %matmul_main.exit

matmul_main.exit:                                 ; preds = %181, %191
  call void @free(ptr noundef %112)
  call void @free(ptr noundef nonnull %10)
  call void @free(ptr noundef nonnull %7)
  call void @free(ptr noundef nonnull %5)
  %196 = load ptr, ptr @stdout_buffer, align 8, !tbaa !15
  %197 = icmp eq ptr %196, null
  br i1 %197, label %198, label %210

198:                                              ; preds = %matmul_main.exit
  %199 = call dereferenceable_or_null(32) ptr @malloc(i64 noundef 32) #10
  %200 = icmp eq ptr %199, null
  br i1 %200, label %201, label %202

201:                                              ; preds = %198
  call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

202:                                              ; preds = %198
  store i64 8192, ptr %199, align 8, !tbaa !17
  %203 = getelementptr inbounds nuw i8, ptr %199, i64 8
  store i64 0, ptr %203, align 8, !tbaa !21
  %204 = getelementptr inbounds nuw i8, ptr %199, i64 24
  store i32 1, ptr %204, align 8, !tbaa !22
  %205 = call dereferenceable_or_null(8192) ptr @malloc(i64 noundef 8192) #10
  %206 = getelementptr inbounds nuw i8, ptr %199, i64 16
  store ptr %205, ptr %206, align 8, !tbaa !23
  %207 = icmp eq ptr %205, null
  br i1 %207, label %208, label %209

208:                                              ; preds = %202
  call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

209:                                              ; preds = %202
  store ptr %199, ptr @stdout_buffer, align 8, !tbaa !15
  br label %210

210:                                              ; preds = %209, %matmul_main.exit
  %211 = load ptr, ptr @stdout_buffer, align 8, !tbaa !15
  %212 = icmp eq ptr %211, null
  br i1 %212, label %mml_sys_flush.exit, label %213

213:                                              ; preds = %210
  %214 = getelementptr inbounds nuw i8, ptr %211, i64 16
  %215 = load ptr, ptr %214, align 8, !tbaa !23
  %216 = icmp eq ptr %215, null
  br i1 %216, label %mml_sys_flush.exit, label %217

217:                                              ; preds = %213
  %218 = getelementptr inbounds nuw i8, ptr %211, i64 8
  %219 = load i64, ptr %218, align 8, !tbaa !21
  %220 = icmp eq i64 %219, 0
  br i1 %220, label %mml_sys_flush.exit, label %221

221:                                              ; preds = %217
  %222 = getelementptr inbounds nuw i8, ptr %211, i64 24
  %223 = load i32, ptr %222, align 8, !tbaa !22
  %224 = call i64 @"\01_write"(i32 noundef %223, ptr noundef nonnull %215, i64 noundef %219) #11
  store i64 0, ptr %218, align 8, !tbaa !21
  br label %mml_sys_flush.exit

mml_sys_flush.exit:                               ; preds = %210, %213, %217, %221
  ret i32 0
}

; Function Attrs: mustprogress nofree nounwind willreturn allockind("alloc,uninitialized") allocsize(0) memory(inaccessiblemem: readwrite, errnomem: write)
declare noalias noundef ptr @malloc(i64 noundef) local_unnamed_addr #1

; Function Attrs: cold noreturn nounwind ssp uwtable(sync)
define internal fastcc void @mml_panic(ptr noundef %0) unnamed_addr #2 {
  %2 = tail call i64 @"\01_write"(i32 noundef 2, ptr noundef nonnull @.str.30, i64 noundef 7) #11
  %3 = tail call i64 @strlen(ptr noundef nonnull dereferenceable(1) %0) #11
  %4 = tail call i64 @"\01_write"(i32 noundef 2, ptr noundef nonnull %0, i64 noundef %3) #11
  %5 = tail call i64 @"\01_write"(i32 noundef 2, ptr noundef nonnull @.str.1, i64 noundef 1) #11
  tail call void @abort() #12
  unreachable
}

declare i64 @"\01_write"(i32 noundef, ptr noundef, i64 noundef) local_unnamed_addr #3

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: read)
declare i64 @strlen(ptr noundef captures(none)) local_unnamed_addr #4

; Function Attrs: cold nofree noreturn nounwind
declare void @abort() local_unnamed_addr #5

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.umin.i64(i64, i64) #6

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #7

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #7

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #7

; Function Attrs: mustprogress nounwind willreturn allockind("free") memory(argmem: readwrite, inaccessiblemem: readwrite)
declare void @free(ptr allocptr noundef captures(none)) local_unnamed_addr #8

declare i64 @"\01_writev"(i32 noundef, ptr noundef, i32 noundef) local_unnamed_addr #3

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #9

attributes #0 = { nounwind "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #1 = { mustprogress nofree nounwind willreturn allockind("alloc,uninitialized") allocsize(0) memory(inaccessiblemem: readwrite, errnomem: write) "alloc-family"="malloc" "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #2 = { cold noreturn nounwind ssp uwtable(sync) "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #3 = { "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #4 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: read) "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #5 = { cold nofree noreturn nounwind "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #6 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #7 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #8 = { mustprogress nounwind willreturn allockind("free") memory(argmem: readwrite, inaccessiblemem: readwrite) "alloc-family"="malloc" "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #9 = { nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #10 = { allocsize(0) }
attributes #11 = { nounwind }
attributes #12 = { cold noreturn nounwind }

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
!10 = !{!4, !4, i64 0}
!11 = distinct !{!11, !12, !13}
!12 = !{!"llvm.loop.mustprogress"}
!13 = !{!"llvm.loop.unroll.disable"}
!14 = distinct !{!14, !12, !13}
!15 = !{!16, !16, i64 0}
!16 = !{!"any pointer", !4, i64 0}
!17 = !{!18, !19, i64 0}
!18 = !{!"", !19, i64 0, !19, i64 8, !20, i64 16, !3, i64 24}
!19 = !{!"long", !4, i64 0}
!20 = !{!"p1 omnipotent char", !16, i64 0}
!21 = !{!18, !19, i64 8}
!22 = !{!18, !3, i64 24}
!23 = !{!18, !20, i64 16}
!24 = !{!25, !16, i64 0}
!25 = !{!"iovec", !16, i64 0, !19, i64 8}
!26 = !{!25, !19, i64 8}
