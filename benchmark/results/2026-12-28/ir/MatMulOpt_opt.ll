; ModuleID = 'MatMulOpt_opt.bc'
source_filename = "llvm-link"
target datalayout = "e-m:o-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-n32:64-S128-Fn32"
target triple = "arm64-apple-macosx26.0.0"

@str.0 = private unnamed_addr constant [16 x i8] c"Trace Checksum: ", align 1
@.str.1 = private unnamed_addr constant [2 x i8] c"\0A\00", align 1
@.str.30 = private unnamed_addr constant [8 x i8] c"panic: \00", align 1
@.str.31 = private unnamed_addr constant [14 x i8] c"out of memory\00", align 1
@stdout_buffer = internal unnamed_addr global ptr null, align 8
@.str.32 = private unnamed_addr constant [27 x i8] c"length exceeds Int32 range\00", align 1

; Function Attrs: nounwind
define noundef i32 @main(i32 %0, ptr nofree readnone captures(none) %1) local_unnamed_addr #0 {
entry:
  %2 = alloca [10 x i8], align 1
  %3 = alloca [12 x i8], align 1
  %calloc71.i = tail call dereferenceable_or_null(1000000) ptr @calloc(i64 1, i64 1000000)
  %4 = icmp eq ptr %calloc71.i, null
  br i1 %4, label %6, label %visit.i.i.preheader.i

visit.i.i.preheader.i:                            ; preds = %entry
  %calloc.i = tail call dereferenceable_or_null(1000000) ptr @calloc(i64 1, i64 1000000)
  %5 = icmp eq ptr %calloc.i, null
  br i1 %5, label %9, label %visit.i.i1.preheader.i

6:                                                ; preds = %entry
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

visit.i.i1.preheader.i:                           ; preds = %visit.i.i.preheader.i
  %7 = tail call dereferenceable_or_null(1000000) ptr @malloc(i64 noundef 1000000) #11
  %8 = icmp eq ptr %7, null
  br i1 %8, label %10, label %tailrec.then.9.i.i.i

9:                                                ; preds = %visit.i.i.preheader.i
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

10:                                               ; preds = %visit.i.i1.preheader.i
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

tailrec.then.9.i.i.i:                             ; preds = %visit.i.i1.preheader.i, %tailrec.then.9.i.i.i
  %indvars.iv.i.i15.i = phi i64 [ %indvars.iv.next.i.i16.i, %tailrec.then.9.i.i.i ], [ 0, %visit.i.i1.preheader.i ]
  %11 = phi i32 [ %13, %tailrec.then.9.i.i.i ], [ 42, %visit.i.i1.preheader.i ]
  %12 = mul i32 %11, 25173
  %13 = add i32 %12, 13849
  %.lhs.trunc.i.i.i = trunc i32 %13 to i16
  %14 = urem i16 %.lhs.trunc.i.i.i, 100
  %.zext.i.i.i = zext nneg i16 %14 to i32
  %15 = add nsw i32 %.zext.i.i.i, -50
  %slot.i.i.i.i = getelementptr inbounds nuw [4 x i8], ptr %calloc71.i, i64 %indvars.iv.i.i15.i
  store i32 %15, ptr %slot.i.i.i.i, align 4
  %indvars.iv.next.i.i16.i = add nuw nsw i64 %indvars.iv.i.i15.i, 1
  %exitcond.not.i.i17.i = icmp eq i64 %indvars.iv.next.i.i16.i, 250000
  br i1 %exitcond.not.i.i17.i, label %tailrec.then.9.i.i18.i, label %tailrec.then.9.i.i.i

tailrec.then.9.i.i18.i:                           ; preds = %tailrec.then.9.i.i.i, %tailrec.then.9.i.i18.i
  %indvars.iv.i.i19.i = phi i64 [ %indvars.iv.next.i.i23.i, %tailrec.then.9.i.i18.i ], [ 0, %tailrec.then.9.i.i.i ]
  %16 = phi i32 [ %18, %tailrec.then.9.i.i18.i ], [ 1337, %tailrec.then.9.i.i.i ]
  %17 = mul i32 %16, 25173
  %18 = add i32 %17, 13849
  %.lhs.trunc.i.i20.i = trunc i32 %18 to i16
  %19 = urem i16 %.lhs.trunc.i.i20.i, 100
  %.zext.i.i21.i = zext nneg i16 %19 to i32
  %20 = add nsw i32 %.zext.i.i21.i, -50
  %slot.i.i.i22.i = getelementptr inbounds nuw [4 x i8], ptr %calloc.i, i64 %indvars.iv.i.i19.i
  store i32 %20, ptr %slot.i.i.i22.i, align 4
  %indvars.iv.next.i.i23.i = add nuw nsw i64 %indvars.iv.i.i19.i, 1
  %exitcond.not.i.i24.i = icmp eq i64 %indvars.iv.next.i.i23.i, 250000
  br i1 %exitcond.not.i.i24.i, label %matmulopt_fill_matrix.exit25.i, label %tailrec.then.9.i.i18.i

matmulopt_fill_matrix.exit25.i:                   ; preds = %tailrec.then.9.i.i18.i
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 4 dereferenceable(1000000) %7, i8 0, i64 1000000, i1 false)
  br label %tailrec.then.11.i.i.i

tailrec.then.11.i.i.i:                            ; preds = %matmulopt_mat_mul_k.exit.i.i.i, %matmulopt_fill_matrix.exit25.i
  %21 = phi i32 [ 0, %matmulopt_fill_matrix.exit25.i ], [ %53, %matmulopt_mat_mul_k.exit.i.i.i ]
  %22 = mul nuw nsw i32 %21, 500
  %23 = zext nneg i32 %22 to i64
  %24 = getelementptr inbounds nuw [4 x i8], ptr %7, i64 %23
  %25 = getelementptr inbounds nuw i8, ptr %24, i64 1984
  br label %iter.check

iter.check:                                       ; preds = %vec.epilog.vector.body, %tailrec.then.11.i.i.i
  %indvars.iv.i.i.i.i = phi i64 [ 0, %tailrec.then.11.i.i.i ], [ %indvars.iv.next.i.i.i.i, %vec.epilog.vector.body ]
  %26 = trunc nuw nsw i64 %indvars.iv.i.i.i.i to i32
  %27 = add nuw nsw i32 %22, %26
  %28 = sext i32 %27 to i64
  %slot.i.i.i.i.i = getelementptr inbounds [4 x i8], ptr %calloc71.i, i64 %28
  %old.i.i.i.i.i = load i32, ptr %slot.i.i.i.i.i, align 4
  %.idx.i.i.i.i = mul nuw nsw i64 %indvars.iv.i.i.i.i, 2000
  %29 = getelementptr inbounds nuw i8, ptr %calloc.i, i64 %.idx.i.i.i.i
  %broadcast.splatinsert = insertelement <4 x i32> poison, i32 %old.i.i.i.i.i, i64 0
  %broadcast.splat = shufflevector <4 x i32> %broadcast.splatinsert, <4 x i32> poison, <4 x i32> zeroinitializer
  br label %vector.body

vector.body:                                      ; preds = %vector.body, %iter.check
  %index = phi i64 [ 0, %iter.check ], [ %index.next, %vector.body ]
  %30 = trunc nuw nsw i64 %index to i32
  %31 = add nuw nsw i32 %22, %30
  %32 = getelementptr inbounds nuw [4 x i8], ptr %29, i64 %index
  %33 = getelementptr inbounds nuw i8, ptr %32, i64 16
  %34 = getelementptr inbounds nuw i8, ptr %32, i64 32
  %35 = getelementptr inbounds nuw i8, ptr %32, i64 48
  %wide.load = load <4 x i32>, ptr %32, align 4
  %wide.load63 = load <4 x i32>, ptr %33, align 4
  %wide.load64 = load <4 x i32>, ptr %34, align 4
  %wide.load65 = load <4 x i32>, ptr %35, align 4
  %36 = sext i32 %31 to i64
  %37 = getelementptr inbounds [4 x i8], ptr %7, i64 %36
  %38 = getelementptr inbounds nuw i8, ptr %37, i64 16
  %39 = getelementptr inbounds nuw i8, ptr %37, i64 32
  %40 = getelementptr inbounds nuw i8, ptr %37, i64 48
  %wide.load66 = load <4 x i32>, ptr %37, align 4
  %wide.load67 = load <4 x i32>, ptr %38, align 4
  %wide.load68 = load <4 x i32>, ptr %39, align 4
  %wide.load69 = load <4 x i32>, ptr %40, align 4
  %41 = mul <4 x i32> %wide.load, %broadcast.splat
  %42 = mul <4 x i32> %wide.load63, %broadcast.splat
  %43 = mul <4 x i32> %wide.load64, %broadcast.splat
  %44 = mul <4 x i32> %wide.load65, %broadcast.splat
  %45 = add <4 x i32> %wide.load66, %41
  %46 = add <4 x i32> %wide.load67, %42
  %47 = add <4 x i32> %wide.load68, %43
  %48 = add <4 x i32> %wide.load69, %44
  store <4 x i32> %45, ptr %37, align 4
  store <4 x i32> %46, ptr %38, align 4
  store <4 x i32> %47, ptr %39, align 4
  store <4 x i32> %48, ptr %40, align 4
  %index.next = add nuw i64 %index, 16
  %49 = icmp eq i64 %index.next, 496
  br i1 %49, label %vec.epilog.vector.body, label %vector.body, !llvm.loop !10

vec.epilog.vector.body:                           ; preds = %vector.body
  %broadcast.splatinsert70 = insertelement <4 x i32> poison, i32 %old.i.i.i.i.i, i64 0
  %broadcast.splat71 = shufflevector <4 x i32> %broadcast.splatinsert70, <4 x i32> poison, <4 x i32> zeroinitializer
  %50 = getelementptr inbounds nuw i8, ptr %29, i64 1984
  %wide.load73 = load <4 x i32>, ptr %50, align 4
  %wide.load74 = load <4 x i32>, ptr %25, align 4
  %51 = mul <4 x i32> %wide.load73, %broadcast.splat71
  %52 = add <4 x i32> %wide.load74, %51
  store <4 x i32> %52, ptr %25, align 4
  %indvars.iv.next.i.i.i.i = add nuw nsw i64 %indvars.iv.i.i.i.i, 1
  %exitcond.not.i.i.i.i = icmp eq i64 %indvars.iv.next.i.i.i.i, 500
  br i1 %exitcond.not.i.i.i.i, label %matmulopt_mat_mul_k.exit.i.i.i, label %iter.check

matmulopt_mat_mul_k.exit.i.i.i:                   ; preds = %vec.epilog.vector.body
  %53 = add nuw nsw i32 %21, 1
  %exitcond.not.i.i26.i = icmp eq i32 %53, 500
  br i1 %exitcond.not.i.i26.i, label %vector.body77, label %tailrec.then.11.i.i.i

vector.body77:                                    ; preds = %matmulopt_mat_mul_k.exit.i.i.i, %vector.body77
  %index78 = phi i64 [ %index.next82, %vector.body77 ], [ 0, %matmulopt_mat_mul_k.exit.i.i.i ]
  %vec.phi = phi i32 [ %69, %vector.body77 ], [ 0, %matmulopt_mat_mul_k.exit.i.i.i ]
  %vec.phi79 = phi i32 [ %70, %vector.body77 ], [ 0, %matmulopt_mat_mul_k.exit.i.i.i ]
  %vec.phi80 = phi i32 [ %71, %vector.body77 ], [ 0, %matmulopt_mat_mul_k.exit.i.i.i ]
  %vec.phi81 = phi i32 [ %72, %vector.body77 ], [ 0, %matmulopt_mat_mul_k.exit.i.i.i ]
  %54 = mul nuw nsw i64 %index78, 2004
  %55 = mul nuw i64 %index78, 2004
  %56 = mul nuw i64 %index78, 2004
  %57 = mul nuw i64 %index78, 2004
  %58 = getelementptr inbounds nuw i8, ptr %7, i64 %54
  %59 = getelementptr inbounds nuw i8, ptr %7, i64 %55
  %60 = getelementptr inbounds nuw i8, ptr %59, i64 2004
  %61 = getelementptr inbounds nuw i8, ptr %7, i64 %56
  %62 = getelementptr inbounds nuw i8, ptr %61, i64 4008
  %63 = getelementptr inbounds nuw i8, ptr %7, i64 %57
  %64 = getelementptr inbounds nuw i8, ptr %63, i64 6012
  %65 = load i32, ptr %58, align 4
  %66 = load i32, ptr %60, align 4
  %67 = load i32, ptr %62, align 4
  %68 = load i32, ptr %64, align 4
  %69 = add i32 %65, %vec.phi
  %70 = add i32 %66, %vec.phi79
  %71 = add i32 %67, %vec.phi80
  %72 = add i32 %68, %vec.phi81
  %index.next82 = add nuw i64 %index78, 4
  %73 = icmp eq i64 %index.next82, 500
  br i1 %73, label %middle.block83, label %vector.body77, !llvm.loop !13

middle.block83:                                   ; preds = %vector.body77
  %bin.rdx = add i32 %70, %69
  %bin.rdx84 = add i32 %71, %bin.rdx
  %bin.rdx85 = add i32 %72, %bin.rdx84
  call void @llvm.lifetime.start.p0(ptr nonnull %3) #12
  call void @llvm.lifetime.start.p0(ptr nonnull %2) #12
  %74 = icmp slt i32 %bin.rdx85, 0
  br i1 %74, label %75, label %78

75:                                               ; preds = %middle.block83
  %76 = getelementptr inbounds nuw i8, ptr %3, i64 1
  store i8 45, ptr %3, align 1, !tbaa !14
  %77 = sub i32 0, %bin.rdx85
  br label %78

78:                                               ; preds = %75, %middle.block83
  %79 = phi ptr [ %76, %75 ], [ %3, %middle.block83 ]
  %80 = phi i64 [ 1, %75 ], [ 0, %middle.block83 ]
  %81 = phi i32 [ %77, %75 ], [ %bin.rdx85, %middle.block83 ]
  br label %82

82:                                               ; preds = %82, %78
  %83 = phi i32 [ %81, %78 ], [ %85, %82 ]
  %84 = phi i64 [ 0, %78 ], [ %90, %82 ]
  %85 = udiv i32 %83, 10
  %86 = mul i32 %85, 246
  %87 = add i32 %86, %83
  %88 = trunc i32 %87 to i8
  %89 = add i8 %88, 48
  %90 = add i64 %84, 1
  %91 = getelementptr inbounds nuw i8, ptr %2, i64 %84
  store i8 %89, ptr %91, align 1, !tbaa !14
  %92 = icmp ult i32 %83, 10
  br i1 %92, label %93, label %82, !llvm.loop !15

93:                                               ; preds = %82
  %94 = add i64 %90, %80
  %95 = icmp ugt i64 %94, 11
  br i1 %95, label %.loopexit.i.i.i, label %96

96:                                               ; preds = %93
  %97 = icmp eq i64 %90, 0
  br i1 %97, label %.loopexit.i.i.i, label %98

98:                                               ; preds = %96
  %99 = icmp ult i64 %90, 8
  br i1 %99, label %.preheader, label %100

100:                                              ; preds = %98
  %101 = icmp ult i64 %90, 64
  br i1 %101, label %133, label %102

102:                                              ; preds = %100
  %103 = and i64 %90, -64
  br label %104

104:                                              ; preds = %104, %102
  %105 = phi i64 [ 0, %102 ], [ %124, %104 ]
  %106 = sub i64 %84, %105
  %107 = getelementptr inbounds nuw i8, ptr %2, i64 %106
  %108 = getelementptr inbounds i8, ptr %107, i64 -15
  %109 = getelementptr inbounds i8, ptr %107, i64 -31
  %110 = getelementptr inbounds i8, ptr %107, i64 -47
  %111 = getelementptr inbounds i8, ptr %107, i64 -63
  %112 = load <16 x i8>, ptr %108, align 1, !tbaa !14
  %113 = load <16 x i8>, ptr %109, align 1, !tbaa !14
  %114 = load <16 x i8>, ptr %110, align 1, !tbaa !14
  %115 = load <16 x i8>, ptr %111, align 1, !tbaa !14
  %116 = shufflevector <16 x i8> %112, <16 x i8> poison, <16 x i32> <i32 15, i32 14, i32 13, i32 12, i32 11, i32 10, i32 9, i32 8, i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %117 = shufflevector <16 x i8> %113, <16 x i8> poison, <16 x i32> <i32 15, i32 14, i32 13, i32 12, i32 11, i32 10, i32 9, i32 8, i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %118 = shufflevector <16 x i8> %114, <16 x i8> poison, <16 x i32> <i32 15, i32 14, i32 13, i32 12, i32 11, i32 10, i32 9, i32 8, i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %119 = shufflevector <16 x i8> %115, <16 x i8> poison, <16 x i32> <i32 15, i32 14, i32 13, i32 12, i32 11, i32 10, i32 9, i32 8, i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %120 = getelementptr inbounds nuw i8, ptr %79, i64 %105
  %121 = getelementptr inbounds nuw i8, ptr %120, i64 16
  %122 = getelementptr inbounds nuw i8, ptr %120, i64 32
  %123 = getelementptr inbounds nuw i8, ptr %120, i64 48
  store <16 x i8> %116, ptr %120, align 1, !tbaa !14
  store <16 x i8> %117, ptr %121, align 1, !tbaa !14
  store <16 x i8> %118, ptr %122, align 1, !tbaa !14
  store <16 x i8> %119, ptr %123, align 1, !tbaa !14
  %124 = add nuw i64 %105, 64
  %125 = icmp eq i64 %124, %103
  br i1 %125, label %126, label %104, !llvm.loop !17

126:                                              ; preds = %104
  %127 = or disjoint i64 %103, %80
  %128 = icmp eq i64 %90, %103
  br i1 %128, label %.loopexit.i.i.i, label %129

129:                                              ; preds = %126
  %130 = and i64 %90, 63
  %131 = and i64 %90, 56
  %132 = icmp eq i64 %131, 0
  br i1 %132, label %.preheader, label %133, !prof !18

133:                                              ; preds = %129, %100
  %134 = phi i64 [ %103, %129 ], [ 0, %100 ]
  %135 = and i64 %90, -8
  br label %136

136:                                              ; preds = %136, %133
  %137 = phi i64 [ %134, %133 ], [ %144, %136 ]
  %138 = sub i64 %84, %137
  %139 = getelementptr inbounds nuw i8, ptr %2, i64 %138
  %140 = getelementptr inbounds i8, ptr %139, i64 -7
  %141 = load <8 x i8>, ptr %140, align 1, !tbaa !14
  %142 = shufflevector <8 x i8> %141, <8 x i8> poison, <8 x i32> <i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %143 = getelementptr inbounds nuw i8, ptr %79, i64 %137
  store <8 x i8> %142, ptr %143, align 1, !tbaa !14
  %144 = add nuw i64 %137, 8
  %145 = icmp eq i64 %144, %135
  br i1 %145, label %146, label %136, !llvm.loop !19

146:                                              ; preds = %136
  %147 = and i64 %90, 7
  %148 = or disjoint i64 %135, %80
  %149 = icmp eq i64 %90, %135
  br i1 %149, label %.loopexit.i.i.i, label %.preheader

.preheader:                                       ; preds = %146, %129, %98
  %.ph = phi i64 [ %147, %146 ], [ %130, %129 ], [ %90, %98 ]
  %.ph92 = phi i64 [ %148, %146 ], [ %127, %129 ], [ %80, %98 ]
  br label %150

150:                                              ; preds = %.preheader, %150
  %151 = phi i64 [ %153, %150 ], [ %.ph, %.preheader ]
  %152 = phi i64 [ %156, %150 ], [ %.ph92, %.preheader ]
  %153 = add i64 %151, -1
  %154 = getelementptr inbounds nuw i8, ptr %2, i64 %153
  %155 = load i8, ptr %154, align 1, !tbaa !14
  %156 = add i64 %152, 1
  %157 = getelementptr inbounds nuw i8, ptr %3, i64 %152
  store i8 %155, ptr %157, align 1, !tbaa !14
  %158 = icmp eq i64 %153, 0
  br i1 %158, label %.loopexit.i.i.i, label %150, !llvm.loop !20

.loopexit.i.i.i:                                  ; preds = %150, %146, %126, %96, %93
  %159 = phi i64 [ 0, %93 ], [ %80, %96 ], [ %148, %146 ], [ %127, %126 ], [ %156, %150 ]
  call void @llvm.lifetime.end.p0(ptr nonnull %2) #12
  %160 = add i64 %159, 1
  %161 = tail call ptr @malloc(i64 noundef %160) #11
  %162 = icmp eq ptr %161, null
  br i1 %162, label %163, label %164

163:                                              ; preds = %.loopexit.i.i.i
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

164:                                              ; preds = %.loopexit.i.i.i
  call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %161, ptr noundef nonnull align 1 %3, i64 noundef %159, i1 noundef false) #12
  %165 = getelementptr inbounds nuw i8, ptr %161, i64 %159
  store i8 0, ptr %165, align 1, !tbaa !14
  call void @llvm.lifetime.end.p0(ptr nonnull %3) #12
  %sext.i = shl i64 %159, 32
  %166 = ashr exact i64 %sext.i, 32
  %167 = add nsw i64 %166, 16
  %168 = icmp ugt i64 %167, 2147483647
  br i1 %168, label %169, label %170

169:                                              ; preds = %164
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.32)
  unreachable

170:                                              ; preds = %164
  %171 = add nsw i64 %166, 17
  %172 = tail call ptr @malloc(i64 noundef %171) #11
  %173 = icmp eq ptr %172, null
  br i1 %173, label %174, label %matmulopt__anon_146.exit.i

174:                                              ; preds = %170
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

matmulopt__anon_146.exit.i:                       ; preds = %170
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 dereferenceable(16) %172, ptr noundef nonnull align 1 dereferenceable(16) @str.0, i64 noundef 16, i1 noundef false) #12
  %175 = getelementptr inbounds nuw i8, ptr %172, i64 16
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %175, ptr noundef nonnull align 1 %161, i64 noundef %166, i1 noundef false) #12
  %176 = getelementptr inbounds nuw i8, ptr %172, i64 %167
  store i8 0, ptr %176, align 1, !tbaa !14
  tail call void @free(ptr noundef nonnull %161)
  %177 = load ptr, ptr @stdout_buffer, align 8, !tbaa !21
  %178 = icmp eq ptr %177, null
  br i1 %178, label %179, label %190

179:                                              ; preds = %matmulopt__anon_146.exit.i
  %180 = tail call dereferenceable_or_null(32) ptr @malloc(i64 noundef 32) #11
  %181 = icmp eq ptr %180, null
  br i1 %181, label %182, label %183

182:                                              ; preds = %179
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

183:                                              ; preds = %179
  store <2 x i64> <i64 8192, i64 0>, ptr %180, align 8, !tbaa !23
  %184 = getelementptr inbounds nuw i8, ptr %180, i64 24
  store i32 1, ptr %184, align 8, !tbaa !25
  %185 = tail call dereferenceable_or_null(8192) ptr @malloc(i64 noundef 8192) #11
  %186 = getelementptr inbounds nuw i8, ptr %180, i64 16
  store ptr %185, ptr %186, align 8, !tbaa !28
  %187 = icmp eq ptr %185, null
  br i1 %187, label %188, label %189

188:                                              ; preds = %183
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

189:                                              ; preds = %183
  store ptr %180, ptr @stdout_buffer, align 8, !tbaa !21
  br label %190

190:                                              ; preds = %189, %matmulopt__anon_146.exit.i
  %191 = phi ptr [ %180, %189 ], [ %177, %matmulopt__anon_146.exit.i ]
  %.not.i = icmp eq i64 %167, 0
  %192 = getelementptr inbounds nuw i8, ptr %191, i64 8
  br i1 %.not.i, label %193, label %195

193:                                              ; preds = %190
  %194 = load i64, ptr %192, align 8, !tbaa !29
  br label %.loopexit10.i.i.i

195:                                              ; preds = %190
  %196 = getelementptr inbounds nuw i8, ptr %191, i64 16
  %197 = getelementptr inbounds nuw i8, ptr %191, i64 24
  %198 = load i64, ptr %192, align 8, !tbaa !29
  br label %199

199:                                              ; preds = %215, %195
  %200 = phi i64 [ %223, %215 ], [ %198, %195 ]
  %201 = phi i64 [ %225, %215 ], [ %167, %195 ]
  %202 = phi ptr [ %224, %215 ], [ %172, %195 ]
  %203 = load i64, ptr %191, align 8, !tbaa !30
  %204 = icmp eq i64 %200, %203
  %205 = load ptr, ptr %196, align 8, !tbaa !28
  br i1 %204, label %206, label %215

206:                                              ; preds = %199
  %207 = icmp eq ptr %205, null
  %208 = icmp eq i64 %200, 0
  %209 = or i1 %208, %207
  br i1 %209, label %215, label %210

210:                                              ; preds = %206
  %211 = load i32, ptr %197, align 8, !tbaa !25
  %212 = tail call i64 @"\01_write"(i32 noundef %211, ptr noundef nonnull %205, i64 noundef %200) #12
  store i64 0, ptr %192, align 8, !tbaa !29
  %213 = load i64, ptr %191, align 8, !tbaa !30
  %214 = load ptr, ptr %196, align 8, !tbaa !28
  br label %215

215:                                              ; preds = %210, %206, %199
  %216 = phi ptr [ %214, %210 ], [ %205, %206 ], [ %205, %199 ]
  %217 = phi i64 [ 0, %210 ], [ %200, %206 ], [ %200, %199 ]
  %218 = phi i64 [ %213, %210 ], [ %200, %206 ], [ %203, %199 ]
  %219 = sub i64 %218, %217
  %220 = tail call i64 @llvm.umin.i64(i64 %201, i64 %219)
  %221 = getelementptr inbounds nuw i8, ptr %216, i64 %217
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef align 1 %221, ptr noundef align 1 %202, i64 noundef %220, i1 noundef false) #12
  %222 = load i64, ptr %192, align 8, !tbaa !29
  %223 = add i64 %222, %220
  store i64 %223, ptr %192, align 8, !tbaa !29
  %224 = getelementptr inbounds nuw i8, ptr %202, i64 %220
  %225 = sub i64 %201, %220
  %226 = icmp eq i64 %225, 0
  br i1 %226, label %.loopexit10.i.i.i, label %199

.loopexit10.i.i.i:                                ; preds = %215, %193
  %227 = phi i64 [ %194, %193 ], [ %223, %215 ]
  %228 = getelementptr inbounds nuw i8, ptr %191, i64 16
  %229 = getelementptr inbounds nuw i8, ptr %191, i64 24
  br label %230

230:                                              ; preds = %251, %.loopexit10.i.i.i
  %231 = phi i64 [ %227, %.loopexit10.i.i.i ], [ %257, %251 ]
  %232 = phi ptr [ @.str.1, %.loopexit10.i.i.i ], [ %258, %251 ]
  %233 = load i64, ptr %191, align 8, !tbaa !30
  %234 = icmp eq i64 %231, %233
  %235 = load ptr, ptr %228, align 8, !tbaa !28
  br i1 %234, label %240, label %.thread.i.i.i

.thread.i.i.i:                                    ; preds = %230
  %236 = getelementptr inbounds nuw i8, ptr %235, i64 %231
  %237 = load i8, ptr %232, align 1
  store i8 %237, ptr %236, align 1
  %238 = load i64, ptr %192, align 8, !tbaa !29
  %239 = add i64 %238, 1
  store i64 %239, ptr %192, align 8, !tbaa !29
  br label %matmulopt_main.exit

240:                                              ; preds = %230
  %241 = icmp eq ptr %235, null
  %242 = icmp eq i64 %231, 0
  %243 = or i1 %242, %241
  br i1 %243, label %251, label %244

244:                                              ; preds = %240
  %245 = load i32, ptr %229, align 8, !tbaa !25
  %246 = tail call i64 @"\01_write"(i32 noundef %245, ptr noundef nonnull %235, i64 noundef %231) #12
  store i64 0, ptr %192, align 8, !tbaa !29
  %247 = load i64, ptr %191, align 8, !tbaa !30
  %248 = load ptr, ptr %228, align 8, !tbaa !28
  %249 = icmp ne i64 %247, 0
  %250 = zext i1 %249 to i64
  br label %251

251:                                              ; preds = %244, %240
  %252 = phi ptr [ %248, %244 ], [ %235, %240 ]
  %253 = phi i64 [ 0, %244 ], [ %231, %240 ]
  %254 = phi i64 [ %250, %244 ], [ 0, %240 ]
  %255 = getelementptr inbounds nuw i8, ptr %252, i64 %253
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef align 1 %255, ptr noundef align 1 %232, i64 noundef %254, i1 noundef false) #12
  %256 = load i64, ptr %192, align 8, !tbaa !29
  %257 = add i64 %256, %254
  store i64 %257, ptr %192, align 8, !tbaa !29
  %258 = getelementptr inbounds nuw i8, ptr %232, i64 %254
  %259 = icmp eq i64 %254, 0
  br i1 %259, label %230, label %matmulopt_main.exit

matmulopt_main.exit:                              ; preds = %251, %.thread.i.i.i
  tail call void @free(ptr noundef nonnull %172)
  tail call void @free(ptr noundef nonnull %7)
  tail call void @free(ptr noundef nonnull %calloc.i)
  tail call void @free(ptr noundef nonnull %calloc71.i)
  %260 = load ptr, ptr @stdout_buffer, align 8, !tbaa !21
  %261 = icmp eq ptr %260, null
  br i1 %261, label %262, label %273

262:                                              ; preds = %matmulopt_main.exit
  %263 = tail call dereferenceable_or_null(32) ptr @malloc(i64 noundef 32) #11
  %264 = icmp eq ptr %263, null
  br i1 %264, label %265, label %266

265:                                              ; preds = %262
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

266:                                              ; preds = %262
  store <2 x i64> <i64 8192, i64 0>, ptr %263, align 8, !tbaa !23
  %267 = getelementptr inbounds nuw i8, ptr %263, i64 24
  store i32 1, ptr %267, align 8, !tbaa !25
  %268 = tail call dereferenceable_or_null(8192) ptr @malloc(i64 noundef 8192) #11
  %269 = getelementptr inbounds nuw i8, ptr %263, i64 16
  store ptr %268, ptr %269, align 8, !tbaa !28
  %270 = icmp eq ptr %268, null
  br i1 %270, label %271, label %272

271:                                              ; preds = %266
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

272:                                              ; preds = %266
  store ptr %263, ptr @stdout_buffer, align 8, !tbaa !21
  br label %277

273:                                              ; preds = %matmulopt_main.exit
  %274 = getelementptr inbounds nuw i8, ptr %260, i64 16
  %275 = load ptr, ptr %274, align 8, !tbaa !28
  %276 = icmp eq ptr %275, null
  br i1 %276, label %mml_sys_flush.exit, label %277

277:                                              ; preds = %273, %272
  %278 = phi ptr [ %263, %272 ], [ %260, %273 ]
  %279 = phi ptr [ %268, %272 ], [ %275, %273 ]
  %280 = getelementptr inbounds nuw i8, ptr %278, i64 8
  %281 = load i64, ptr %280, align 8, !tbaa !29
  %282 = icmp eq i64 %281, 0
  br i1 %282, label %mml_sys_flush.exit, label %283

283:                                              ; preds = %277
  %284 = getelementptr inbounds nuw i8, ptr %278, i64 24
  %285 = load i32, ptr %284, align 8, !tbaa !25
  %286 = tail call i64 @"\01_write"(i32 noundef %285, ptr noundef nonnull %279, i64 noundef %281) #12
  store i64 0, ptr %280, align 8, !tbaa !29
  br label %mml_sys_flush.exit

mml_sys_flush.exit:                               ; preds = %273, %277, %283
  ret i32 0
}

; Function Attrs: mustprogress nofree nounwind willreturn allockind("alloc,uninitialized") allocsize(0) memory(inaccessiblemem: readwrite, errnomem: write)
declare noalias noundef ptr @malloc(i64 noundef) local_unnamed_addr #1

; Function Attrs: cold noreturn nounwind ssp uwtable(sync)
define internal fastcc void @mml_panic(ptr noundef %0) unnamed_addr #2 {
  %2 = tail call i64 @"\01_write"(i32 noundef 2, ptr noundef nonnull @.str.30, i64 noundef 7) #12
  %3 = tail call i64 @strlen(ptr noundef nonnull dereferenceable(1) %0) #12
  %4 = tail call i64 @"\01_write"(i32 noundef 2, ptr noundef nonnull %0, i64 noundef %3) #12
  %5 = tail call i64 @"\01_write"(i32 noundef 2, ptr noundef nonnull @.str.1, i64 noundef 1) #12
  tail call void @abort() #13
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

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #9

; Function Attrs: nofree nounwind willreturn allockind("alloc,zeroed") allocsize(0,1) memory(inaccessiblemem: readwrite, errnomem: write)
declare noalias noundef ptr @calloc(i64 noundef, i64 noundef) local_unnamed_addr #10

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
attributes #10 = { nofree nounwind willreturn allockind("alloc,zeroed") allocsize(0,1) memory(inaccessiblemem: readwrite, errnomem: write) "alloc-family"="malloc" }
attributes #11 = { allocsize(0) }
attributes #12 = { nounwind }
attributes #13 = { cold noreturn nounwind }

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
!10 = distinct !{!10, !11, !12}
!11 = !{!"llvm.loop.isvectorized", i32 1}
!12 = !{!"llvm.loop.unroll.runtime.disable"}
!13 = distinct !{!13, !11, !12}
!14 = !{!4, !4, i64 0}
!15 = distinct !{!15, !16}
!16 = !{!"llvm.loop.mustprogress"}
!17 = distinct !{!17, !16, !11, !12}
!18 = !{!"branch_weights", i32 8, i32 56}
!19 = distinct !{!19, !16, !11, !12}
!20 = distinct !{!20, !16, !12, !11}
!21 = !{!22, !22, i64 0}
!22 = !{!"any pointer", !4, i64 0}
!23 = !{!24, !24, i64 0}
!24 = !{!"long", !4, i64 0}
!25 = !{!26, !3, i64 24}
!26 = !{!"", !24, i64 0, !24, i64 8, !27, i64 16, !3, i64 24}
!27 = !{!"p1 omnipotent char", !22, i64 0}
!28 = !{!26, !27, i64 16}
!29 = !{!26, !24, i64 8}
!30 = !{!26, !24, i64 0}
