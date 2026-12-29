; ModuleID = 'MatMulOpt_opt.bc'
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
  br i1 %exitcond.not.i.i22.i, label %matmulopt_fill_matrix.exit23.i, label %tailrec.then.9.i.i18.i

matmulopt_fill_matrix.exit23.i:                   ; preds = %tailrec.then.9.i.i18.i
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 4 dereferenceable(1000000) %10, i8 0, i64 1000000, i1 false)
  br label %tailrec.then.11.i.i.i

tailrec.then.11.i.i.i:                            ; preds = %matmulopt_mat_mul_k.exit.i.i.i, %matmulopt_fill_matrix.exit23.i
  %26 = phi i32 [ 0, %matmulopt_fill_matrix.exit23.i ], [ %37, %matmulopt_mat_mul_k.exit.i.i.i ]
  %27 = mul nuw nsw i32 %26, 500
  br label %tailrec.then.13.i.i.i.i

tailrec.then.13.i.i.i.i:                          ; preds = %matmulopt_mat_mul_j.exit.i.i.i.i, %tailrec.then.11.i.i.i
  %indvars.iv.i.i.i.i = phi i64 [ 0, %tailrec.then.11.i.i.i ], [ %indvars.iv.next.i.i.i.i, %matmulopt_mat_mul_j.exit.i.i.i.i ]
  %28 = trunc nuw nsw i64 %indvars.iv.i.i.i.i to i32
  %29 = add nuw nsw i32 %27, %28
  %30 = sext i32 %29 to i64
  %slot.i.i.i.i.i = getelementptr inbounds [4 x i8], ptr %5, i64 %30
  %old.i.i.i.i.i = load i32, ptr %slot.i.i.i.i.i, align 4
  %.idx.i.i.i.i = mul nuw nsw i64 %indvars.iv.i.i.i.i, 2000
  %31 = getelementptr inbounds nuw i8, ptr %7, i64 %.idx.i.i.i.i
  br label %tailrec.then.15.i.i.i.i.i

tailrec.then.15.i.i.i.i.i:                        ; preds = %tailrec.then.15.i.i.i.i.i, %tailrec.then.13.i.i.i.i
  %indvars.iv.i.i.i.i.i = phi i64 [ 0, %tailrec.then.13.i.i.i.i ], [ %indvars.iv.next.i.i.i.i.i, %tailrec.then.15.i.i.i.i.i ]
  %32 = trunc nuw nsw i64 %indvars.iv.i.i.i.i.i to i32
  %33 = add nuw nsw i32 %27, %32
  %slot.i.i.i.i.i.i = getelementptr inbounds nuw [4 x i8], ptr %31, i64 %indvars.iv.i.i.i.i.i
  %old.i.i.i.i.i.i = load i32, ptr %slot.i.i.i.i.i.i, align 4
  %34 = sext i32 %33 to i64
  %slot.i3.i.i.i.i.i = getelementptr inbounds [4 x i8], ptr %10, i64 %34
  %old.i4.i.i.i.i.i = load i32, ptr %slot.i3.i.i.i.i.i, align 4
  %35 = mul i32 %old.i.i.i.i.i.i, %old.i.i.i.i.i
  %36 = add i32 %old.i4.i.i.i.i.i, %35
  store i32 %36, ptr %slot.i3.i.i.i.i.i, align 4
  %indvars.iv.next.i.i.i.i.i = add nuw nsw i64 %indvars.iv.i.i.i.i.i, 1
  %exitcond.not.i.i.i.i.i = icmp eq i64 %indvars.iv.next.i.i.i.i.i, 500
  br i1 %exitcond.not.i.i.i.i.i, label %matmulopt_mat_mul_j.exit.i.i.i.i, label %tailrec.then.15.i.i.i.i.i

matmulopt_mat_mul_j.exit.i.i.i.i:                 ; preds = %tailrec.then.15.i.i.i.i.i
  %indvars.iv.next.i.i.i.i = add nuw nsw i64 %indvars.iv.i.i.i.i, 1
  %exitcond.not.i.i.i.i = icmp eq i64 %indvars.iv.next.i.i.i.i, 500
  br i1 %exitcond.not.i.i.i.i, label %matmulopt_mat_mul_k.exit.i.i.i, label %tailrec.then.13.i.i.i.i

matmulopt_mat_mul_k.exit.i.i.i:                   ; preds = %matmulopt_mat_mul_j.exit.i.i.i.i
  %37 = add nuw nsw i32 %26, 1
  %exitcond.not.i.i24.i = icmp eq i32 %37, 500
  br i1 %exitcond.not.i.i24.i, label %tailrec.then.9.i.i25.i, label %tailrec.then.11.i.i.i

tailrec.then.9.i.i25.i:                           ; preds = %matmulopt_mat_mul_k.exit.i.i.i, %tailrec.then.9.i.i25.i
  %indvars.iv.i.i26.i = phi i64 [ %indvars.iv.next.i.i28.i.3, %tailrec.then.9.i.i25.i ], [ 0, %matmulopt_mat_mul_k.exit.i.i.i ]
  %38 = phi i32 [ %45, %tailrec.then.9.i.i25.i ], [ 0, %matmulopt_mat_mul_k.exit.i.i.i ]
  %39 = phi i32 [ %48, %tailrec.then.9.i.i25.i ], [ 0, %matmulopt_mat_mul_k.exit.i.i.i ]
  %40 = phi i32 [ %51, %tailrec.then.9.i.i25.i ], [ 0, %matmulopt_mat_mul_k.exit.i.i.i ]
  %41 = phi i32 [ %42, %tailrec.then.9.i.i25.i ], [ 0, %matmulopt_mat_mul_k.exit.i.i.i ]
  %slot.i.idx.i.i.i = mul nuw nsw i64 %indvars.iv.i.i26.i, 2004
  %slot.i.i.i27.i = getelementptr inbounds nuw i8, ptr %10, i64 %slot.i.idx.i.i.i
  %old.i.i.i.i = load i32, ptr %slot.i.i.i27.i, align 4
  %42 = add i32 %old.i.i.i.i, %41
  %43 = mul nuw i64 %indvars.iv.i.i26.i, 2004
  %44 = getelementptr inbounds nuw i8, ptr %10, i64 %43
  %slot.i.i.i27.i.1 = getelementptr inbounds nuw i8, ptr %44, i64 2004
  %old.i.i.i.i.1 = load i32, ptr %slot.i.i.i27.i.1, align 4
  %45 = add i32 %old.i.i.i.i.1, %38
  %46 = mul nuw i64 %indvars.iv.i.i26.i, 2004
  %47 = getelementptr inbounds nuw i8, ptr %10, i64 %46
  %slot.i.i.i27.i.2 = getelementptr inbounds nuw i8, ptr %47, i64 4008
  %old.i.i.i.i.2 = load i32, ptr %slot.i.i.i27.i.2, align 4
  %48 = add i32 %old.i.i.i.i.2, %39
  %49 = mul nuw i64 %indvars.iv.i.i26.i, 2004
  %50 = getelementptr inbounds nuw i8, ptr %10, i64 %49
  %slot.i.i.i27.i.3 = getelementptr inbounds nuw i8, ptr %50, i64 6012
  %old.i.i.i.i.3 = load i32, ptr %slot.i.i.i27.i.3, align 4
  %indvars.iv.next.i.i28.i.3 = add nuw nsw i64 %indvars.iv.i.i26.i, 4
  %51 = add i32 %old.i.i.i.i.3, %40
  %exitcond.not.i.i29.i.3 = icmp eq i64 %indvars.iv.next.i.i28.i.3, 500
  br i1 %exitcond.not.i.i29.i.3, label %matmulopt_trace.exit.i, label %tailrec.then.9.i.i25.i

matmulopt_trace.exit.i:                           ; preds = %tailrec.then.9.i.i25.i
  %bin.rdx = add i32 %45, %42
  %bin.rdx26 = add i32 %48, %bin.rdx
  %bin.rdx27 = add i32 %51, %bin.rdx26
  call void @llvm.lifetime.start.p0(ptr nonnull %4) #11
  call void @llvm.lifetime.start.p0(ptr nonnull %3) #11
  %52 = icmp slt i32 %bin.rdx27, 0
  br i1 %52, label %53, label %55

53:                                               ; preds = %matmulopt_trace.exit.i
  store i8 45, ptr %4, align 1, !tbaa !10
  %54 = sub i32 0, %bin.rdx27
  br label %55

55:                                               ; preds = %53, %matmulopt_trace.exit.i
  %56 = phi i64 [ 1, %53 ], [ 0, %matmulopt_trace.exit.i ]
  %57 = phi i32 [ %54, %53 ], [ %bin.rdx27, %matmulopt_trace.exit.i ]
  br label %58

58:                                               ; preds = %58, %55
  %59 = phi i32 [ %57, %55 ], [ %61, %58 ]
  %60 = phi i64 [ 0, %55 ], [ %66, %58 ]
  %61 = udiv i32 %59, 10
  %62 = mul i32 %61, 246
  %63 = add i32 %62, %59
  %64 = trunc i32 %63 to i8
  %65 = add i8 %64, 48
  %66 = add i64 %60, 1
  %67 = getelementptr inbounds nuw i8, ptr %3, i64 %60
  store i8 %65, ptr %67, align 1, !tbaa !10
  %68 = icmp ult i32 %59, 10
  br i1 %68, label %69, label %58, !llvm.loop !11

69:                                               ; preds = %58
  %70 = add i64 %66, %56
  %71 = icmp ugt i64 %70, 11
  br i1 %71, label %.loopexit.i.i.i, label %72

72:                                               ; preds = %69
  %73 = icmp eq i64 %66, 0
  br i1 %73, label %.loopexit.i.i.i, label %.preheader.i.i.i

.preheader.i.i.i:                                 ; preds = %72, %.preheader.i.i.i
  %74 = phi i64 [ %76, %.preheader.i.i.i ], [ %66, %72 ]
  %75 = phi i64 [ %79, %.preheader.i.i.i ], [ %56, %72 ]
  %76 = add i64 %74, -1
  %77 = getelementptr inbounds nuw i8, ptr %3, i64 %76
  %78 = load i8, ptr %77, align 1, !tbaa !10
  %79 = add i64 %75, 1
  %80 = getelementptr inbounds nuw i8, ptr %4, i64 %75
  store i8 %78, ptr %80, align 1, !tbaa !10
  %81 = icmp eq i64 %76, 0
  br i1 %81, label %.loopexit.i.i.i, label %.preheader.i.i.i, !llvm.loop !14

.loopexit.i.i.i:                                  ; preds = %.preheader.i.i.i, %72, %69
  %82 = phi i64 [ 0, %69 ], [ %56, %72 ], [ %79, %.preheader.i.i.i ]
  call void @llvm.lifetime.end.p0(ptr nonnull %3) #11
  %83 = add i64 %82, 1
  %84 = tail call ptr @malloc(i64 noundef %83) #10
  %85 = icmp eq ptr %84, null
  br i1 %85, label %86, label %matmulopt__anon_145.exit.i

86:                                               ; preds = %.loopexit.i.i.i
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

matmulopt__anon_145.exit.i:                       ; preds = %.loopexit.i.i.i
  call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %84, ptr noundef nonnull align 1 %4, i64 noundef %82, i1 noundef false) #11
  %87 = getelementptr inbounds nuw i8, ptr %84, i64 %82
  store i8 0, ptr %87, align 1, !tbaa !10
  call void @llvm.lifetime.end.p0(ptr nonnull %4) #11
  %sext.i = shl i64 %82, 32
  %88 = ashr exact i64 %sext.i, 32
  %89 = add nsw i64 %88, 16
  %90 = icmp ugt i64 %89, 2147483647
  br i1 %90, label %91, label %92

91:                                               ; preds = %matmulopt__anon_145.exit.i
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.32)
  unreachable

92:                                               ; preds = %matmulopt__anon_145.exit.i
  %93 = add nsw i64 %88, 17
  %94 = tail call ptr @malloc(i64 noundef %93) #10
  %95 = icmp eq ptr %94, null
  br i1 %95, label %96, label %matmulopt_op.plus_plus.2.exit.i

96:                                               ; preds = %92
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

matmulopt_op.plus_plus.2.exit.i:                  ; preds = %92
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 dereferenceable(16) %94, ptr noundef nonnull align 1 dereferenceable(16) @str.0, i64 noundef 16, i1 noundef false) #11
  %97 = getelementptr inbounds nuw i8, ptr %94, i64 16
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %97, ptr noundef nonnull align 1 %84, i64 noundef %88, i1 noundef false) #11
  %98 = getelementptr inbounds nuw i8, ptr %94, i64 %89
  store i8 0, ptr %98, align 1, !tbaa !10
  tail call void @free(ptr noundef %84)
  %99 = load ptr, ptr @stdout_buffer, align 8, !tbaa !15
  %100 = icmp eq ptr %99, null
  br i1 %100, label %101, label %113

101:                                              ; preds = %matmulopt_op.plus_plus.2.exit.i
  %102 = tail call dereferenceable_or_null(32) ptr @malloc(i64 noundef 32) #10
  %103 = icmp eq ptr %102, null
  br i1 %103, label %104, label %105

104:                                              ; preds = %101
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

105:                                              ; preds = %101
  store i64 8192, ptr %102, align 8, !tbaa !17
  %106 = getelementptr inbounds nuw i8, ptr %102, i64 8
  store i64 0, ptr %106, align 8, !tbaa !21
  %107 = getelementptr inbounds nuw i8, ptr %102, i64 24
  store i32 1, ptr %107, align 8, !tbaa !22
  %108 = tail call dereferenceable_or_null(8192) ptr @malloc(i64 noundef 8192) #10
  %109 = getelementptr inbounds nuw i8, ptr %102, i64 16
  store ptr %108, ptr %109, align 8, !tbaa !23
  %110 = icmp eq ptr %108, null
  br i1 %110, label %111, label %112

111:                                              ; preds = %105
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

112:                                              ; preds = %105
  store ptr %102, ptr @stdout_buffer, align 8, !tbaa !15
  br label %113

113:                                              ; preds = %112, %matmulopt_op.plus_plus.2.exit.i
  %114 = load ptr, ptr @stdout_buffer, align 8, !tbaa !15
  %115 = icmp eq ptr %114, null
  br i1 %115, label %173, label %116

116:                                              ; preds = %113
  %.not.i = icmp eq i64 %89, 0
  br i1 %.not.i, label %.loopexit8.i.i.i, label %117

117:                                              ; preds = %116
  %118 = getelementptr inbounds nuw i8, ptr %114, i64 8
  %119 = getelementptr inbounds nuw i8, ptr %114, i64 16
  %120 = getelementptr inbounds nuw i8, ptr %114, i64 24
  br label %121

121:                                              ; preds = %135, %117
  %122 = phi i64 [ %145, %135 ], [ %89, %117 ]
  %123 = phi ptr [ %144, %135 ], [ %94, %117 ]
  %124 = load i64, ptr %118, align 8, !tbaa !21
  %125 = load i64, ptr %114, align 8, !tbaa !17
  %126 = icmp eq i64 %124, %125
  br i1 %126, label %127, label %135

127:                                              ; preds = %121
  %128 = load ptr, ptr %119, align 8, !tbaa !23
  %129 = icmp eq ptr %128, null
  %130 = icmp eq i64 %124, 0
  %131 = or i1 %130, %129
  br i1 %131, label %135, label %132

132:                                              ; preds = %127
  %133 = load i32, ptr %120, align 8, !tbaa !22
  %134 = tail call i64 @"\01_write"(i32 noundef %133, ptr noundef nonnull %128, i64 noundef %124) #11
  store i64 0, ptr %118, align 8, !tbaa !21
  br label %135

135:                                              ; preds = %132, %127, %121
  %136 = load i64, ptr %114, align 8, !tbaa !17
  %137 = load i64, ptr %118, align 8, !tbaa !21
  %138 = sub i64 %136, %137
  %139 = tail call i64 @llvm.umin.i64(i64 %122, i64 %138)
  %140 = load ptr, ptr %119, align 8, !tbaa !23
  %141 = getelementptr inbounds nuw i8, ptr %140, i64 %137
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef align 1 %141, ptr noundef align 1 %123, i64 noundef %139, i1 noundef false) #11
  %142 = load i64, ptr %118, align 8, !tbaa !21
  %143 = add i64 %142, %139
  store i64 %143, ptr %118, align 8, !tbaa !21
  %144 = getelementptr inbounds nuw i8, ptr %123, i64 %139
  %145 = sub i64 %122, %139
  %146 = icmp eq i64 %145, 0
  br i1 %146, label %.loopexit8.i.i.i, label %121

.loopexit8.i.i.i:                                 ; preds = %135, %116
  %147 = getelementptr inbounds nuw i8, ptr %114, i64 8
  %148 = getelementptr inbounds nuw i8, ptr %114, i64 16
  %149 = getelementptr inbounds nuw i8, ptr %114, i64 24
  br label %150

150:                                              ; preds = %163, %.loopexit8.i.i.i
  %151 = phi ptr [ @.str.1, %.loopexit8.i.i.i ], [ %172, %163 ]
  %152 = load i64, ptr %147, align 8, !tbaa !21
  %153 = load i64, ptr %114, align 8, !tbaa !17
  %154 = icmp eq i64 %152, %153
  br i1 %154, label %155, label %163

155:                                              ; preds = %150
  %156 = load ptr, ptr %148, align 8, !tbaa !23
  %157 = icmp eq ptr %156, null
  %158 = icmp eq i64 %152, 0
  %159 = or i1 %158, %157
  br i1 %159, label %163, label %160

160:                                              ; preds = %155
  %161 = load i32, ptr %149, align 8, !tbaa !22
  %162 = tail call i64 @"\01_write"(i32 noundef %161, ptr noundef nonnull %156, i64 noundef %152) #11
  store i64 0, ptr %147, align 8, !tbaa !21
  br label %163

163:                                              ; preds = %160, %155, %150
  %164 = load i64, ptr %114, align 8, !tbaa !17
  %165 = load i64, ptr %147, align 8, !tbaa !21
  %166 = icmp ne i64 %164, %165
  %167 = zext i1 %166 to i64
  %168 = load ptr, ptr %148, align 8, !tbaa !23
  %169 = getelementptr inbounds nuw i8, ptr %168, i64 %165
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef align 1 %169, ptr noundef align 1 %151, i64 noundef %167, i1 noundef false) #11
  %170 = load i64, ptr %147, align 8, !tbaa !21
  %171 = add i64 %170, %167
  store i64 %171, ptr %147, align 8, !tbaa !21
  %172 = getelementptr inbounds nuw i8, ptr %151, i64 %167
  br i1 %166, label %matmulopt_main.exit, label %150

173:                                              ; preds = %113
  call void @llvm.lifetime.start.p0(ptr nonnull %2) #11
  store ptr %94, ptr %2, align 8, !tbaa !24
  %174 = getelementptr inbounds nuw i8, ptr %2, i64 8
  store i64 %89, ptr %174, align 8, !tbaa !26
  %175 = getelementptr inbounds nuw i8, ptr %2, i64 16
  store ptr @.str.1, ptr %175, align 8, !tbaa !24
  %176 = getelementptr inbounds nuw i8, ptr %2, i64 24
  store i64 1, ptr %176, align 8, !tbaa !26
  %177 = call i64 @"\01_writev"(i32 noundef 1, ptr noundef nonnull %2, i32 noundef 2) #11
  call void @llvm.lifetime.end.p0(ptr nonnull %2) #11
  br label %matmulopt_main.exit

matmulopt_main.exit:                              ; preds = %163, %173
  call void @free(ptr noundef %94)
  call void @free(ptr noundef nonnull %10)
  call void @free(ptr noundef nonnull %7)
  call void @free(ptr noundef nonnull %5)
  %178 = load ptr, ptr @stdout_buffer, align 8, !tbaa !15
  %179 = icmp eq ptr %178, null
  br i1 %179, label %180, label %192

180:                                              ; preds = %matmulopt_main.exit
  %181 = call dereferenceable_or_null(32) ptr @malloc(i64 noundef 32) #10
  %182 = icmp eq ptr %181, null
  br i1 %182, label %183, label %184

183:                                              ; preds = %180
  call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

184:                                              ; preds = %180
  store i64 8192, ptr %181, align 8, !tbaa !17
  %185 = getelementptr inbounds nuw i8, ptr %181, i64 8
  store i64 0, ptr %185, align 8, !tbaa !21
  %186 = getelementptr inbounds nuw i8, ptr %181, i64 24
  store i32 1, ptr %186, align 8, !tbaa !22
  %187 = call dereferenceable_or_null(8192) ptr @malloc(i64 noundef 8192) #10
  %188 = getelementptr inbounds nuw i8, ptr %181, i64 16
  store ptr %187, ptr %188, align 8, !tbaa !23
  %189 = icmp eq ptr %187, null
  br i1 %189, label %190, label %191

190:                                              ; preds = %184
  call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

191:                                              ; preds = %184
  store ptr %181, ptr @stdout_buffer, align 8, !tbaa !15
  br label %192

192:                                              ; preds = %191, %matmulopt_main.exit
  %193 = load ptr, ptr @stdout_buffer, align 8, !tbaa !15
  %194 = icmp eq ptr %193, null
  br i1 %194, label %mml_sys_flush.exit, label %195

195:                                              ; preds = %192
  %196 = getelementptr inbounds nuw i8, ptr %193, i64 16
  %197 = load ptr, ptr %196, align 8, !tbaa !23
  %198 = icmp eq ptr %197, null
  br i1 %198, label %mml_sys_flush.exit, label %199

199:                                              ; preds = %195
  %200 = getelementptr inbounds nuw i8, ptr %193, i64 8
  %201 = load i64, ptr %200, align 8, !tbaa !21
  %202 = icmp eq i64 %201, 0
  br i1 %202, label %mml_sys_flush.exit, label %203

203:                                              ; preds = %199
  %204 = getelementptr inbounds nuw i8, ptr %193, i64 24
  %205 = load i32, ptr %204, align 8, !tbaa !22
  %206 = call i64 @"\01_write"(i32 noundef %205, ptr noundef nonnull %197, i64 noundef %201) #11
  store i64 0, ptr %200, align 8, !tbaa !21
  br label %mml_sys_flush.exit

mml_sys_flush.exit:                               ; preds = %192, %195, %199, %203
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
