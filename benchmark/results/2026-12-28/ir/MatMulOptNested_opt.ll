; ModuleID = 'MatMulOptNested_opt.bc'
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
  br i1 %8, label %10, label %tailrec.then.12.i.i.i

9:                                                ; preds = %visit.i.i.preheader.i
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

10:                                               ; preds = %visit.i.i1.preheader.i
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

tailrec.then.12.i.i.i:                            ; preds = %visit.i.i1.preheader.i, %tailrec.then.12.i.i.i
  %indvars.iv.i.i15.i = phi i64 [ %indvars.iv.next.i.i16.i, %tailrec.then.12.i.i.i ], [ 0, %visit.i.i1.preheader.i ]
  %11 = phi i32 [ %13, %tailrec.then.12.i.i.i ], [ 42, %visit.i.i1.preheader.i ]
  %12 = mul i32 %11, 25173
  %13 = add i32 %12, 13849
  %.lhs.trunc.i.i = trunc i32 %13 to i16
  %14 = urem i16 %.lhs.trunc.i.i, 100
  %.zext.i.i = zext nneg i16 %14 to i32
  %15 = add nsw i32 %.zext.i.i, -50
  %slot.i.i.i.i = getelementptr inbounds nuw [4 x i8], ptr %calloc71.i, i64 %indvars.iv.i.i15.i
  store i32 %15, ptr %slot.i.i.i.i, align 4
  %indvars.iv.next.i.i16.i = add nuw nsw i64 %indvars.iv.i.i15.i, 1
  %exitcond.not.i.i17.i = icmp eq i64 %indvars.iv.next.i.i16.i, 250000
  br i1 %exitcond.not.i.i17.i, label %tailrec.then.12.i.i18.i, label %tailrec.then.12.i.i.i

tailrec.then.12.i.i18.i:                          ; preds = %tailrec.then.12.i.i.i, %tailrec.then.12.i.i18.i
  %indvars.iv.i.i19.i = phi i64 [ %indvars.iv.next.i.i23.i, %tailrec.then.12.i.i18.i ], [ 0, %tailrec.then.12.i.i.i ]
  %16 = phi i32 [ %18, %tailrec.then.12.i.i18.i ], [ 1337, %tailrec.then.12.i.i.i ]
  %17 = mul i32 %16, 25173
  %18 = add i32 %17, 13849
  %.lhs.trunc.i20.i = trunc i32 %18 to i16
  %19 = urem i16 %.lhs.trunc.i20.i, 100
  %.zext.i21.i = zext nneg i16 %19 to i32
  %20 = add nsw i32 %.zext.i21.i, -50
  %slot.i.i.i22.i = getelementptr inbounds nuw [4 x i8], ptr %calloc.i, i64 %indvars.iv.i.i19.i
  store i32 %20, ptr %slot.i.i.i22.i, align 4
  %indvars.iv.next.i.i23.i = add nuw nsw i64 %indvars.iv.i.i19.i, 1
  %exitcond.not.i.i24.i = icmp eq i64 %indvars.iv.next.i.i23.i, 250000
  br i1 %exitcond.not.i.i24.i, label %matmuloptnested_fill_matrix.exit25.i, label %tailrec.then.12.i.i18.i

matmuloptnested_fill_matrix.exit25.i:             ; preds = %tailrec.then.12.i.i18.i
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 4 dereferenceable(1000000) %7, i8 0, i64 1000000, i1 false)
  br label %tailrec.then.22.i.i.i

tailrec.then.22.i.i.i:                            ; preds = %matmuloptnested_mat_mul_k_69.exit.loopexit.i.i.i, %matmuloptnested_fill_matrix.exit25.i
  %21 = phi i32 [ %59, %matmuloptnested_mat_mul_k_69.exit.loopexit.i.i.i ], [ 0, %matmuloptnested_fill_matrix.exit25.i ]
  %22 = mul nuw nsw i32 %21, 500
  %23 = zext nneg i32 %22 to i64
  %24 = getelementptr inbounds nuw [4 x i8], ptr %7, i64 %23
  %25 = getelementptr inbounds nuw i8, ptr %24, i64 1984
  br label %iter.check

iter.check:                                       ; preds = %vec.epilog.vector.body, %tailrec.then.22.i.i.i
  %indvars.iv.i.i.i.i = phi i64 [ 0, %tailrec.then.22.i.i.i ], [ %indvars.iv.next.i.i.i.i, %vec.epilog.vector.body ]
  %26 = trunc nsw i64 %indvars.iv.i.i.i.i to i32
  %27 = add nuw nsw i32 %22, %26
  %28 = sext i32 %27 to i64
  %slot.i.i.i.i.i = getelementptr inbounds [4 x i8], ptr %calloc71.i, i64 %28
  %old.i.i.i.i.i = load i32, ptr %slot.i.i.i.i.i, align 4
  %29 = mul nuw nsw i64 %indvars.iv.i.i.i.i, 500
  %broadcast.splatinsert = insertelement <4 x i32> poison, i32 %old.i.i.i.i.i, i64 0
  %broadcast.splat = shufflevector <4 x i32> %broadcast.splatinsert, <4 x i32> poison, <4 x i32> zeroinitializer
  br label %vector.body

vector.body:                                      ; preds = %vector.body, %iter.check
  %index = phi i64 [ 0, %iter.check ], [ %index.next, %vector.body ]
  %30 = trunc nsw i64 %index to i32
  %31 = add nuw nsw i32 %22, %30
  %32 = add nuw nsw i64 %index, %29
  %33 = shl i64 %32, 32
  %34 = ashr exact i64 %33, 30
  %35 = getelementptr inbounds i8, ptr %calloc.i, i64 %34
  %36 = getelementptr inbounds nuw i8, ptr %35, i64 16
  %37 = getelementptr inbounds nuw i8, ptr %35, i64 32
  %38 = getelementptr inbounds nuw i8, ptr %35, i64 48
  %wide.load = load <4 x i32>, ptr %35, align 4
  %wide.load63 = load <4 x i32>, ptr %36, align 4
  %wide.load64 = load <4 x i32>, ptr %37, align 4
  %wide.load65 = load <4 x i32>, ptr %38, align 4
  %39 = sext i32 %31 to i64
  %40 = getelementptr inbounds [4 x i8], ptr %7, i64 %39
  %41 = getelementptr inbounds nuw i8, ptr %40, i64 16
  %42 = getelementptr inbounds nuw i8, ptr %40, i64 32
  %43 = getelementptr inbounds nuw i8, ptr %40, i64 48
  %wide.load66 = load <4 x i32>, ptr %40, align 4
  %wide.load67 = load <4 x i32>, ptr %41, align 4
  %wide.load68 = load <4 x i32>, ptr %42, align 4
  %wide.load69 = load <4 x i32>, ptr %43, align 4
  %44 = mul <4 x i32> %wide.load, %broadcast.splat
  %45 = mul <4 x i32> %wide.load63, %broadcast.splat
  %46 = mul <4 x i32> %wide.load64, %broadcast.splat
  %47 = mul <4 x i32> %wide.load65, %broadcast.splat
  %48 = add <4 x i32> %wide.load66, %44
  %49 = add <4 x i32> %wide.load67, %45
  %50 = add <4 x i32> %wide.load68, %46
  %51 = add <4 x i32> %wide.load69, %47
  store <4 x i32> %48, ptr %40, align 4
  store <4 x i32> %49, ptr %41, align 4
  store <4 x i32> %50, ptr %42, align 4
  store <4 x i32> %51, ptr %43, align 4
  %index.next = add nuw i64 %index, 16
  %52 = icmp eq i64 %index.next, 496
  br i1 %52, label %vec.epilog.vector.body, label %vector.body, !llvm.loop !10

vec.epilog.vector.body:                           ; preds = %vector.body
  %broadcast.splatinsert70 = insertelement <4 x i32> poison, i32 %old.i.i.i.i.i, i64 0
  %broadcast.splat71 = shufflevector <4 x i32> %broadcast.splatinsert70, <4 x i32> poison, <4 x i32> zeroinitializer
  %53 = mul i64 %indvars.iv.i.i.i.i, 2147483648000
  %54 = add i64 %53, 2130303778816
  %55 = ashr exact i64 %54, 30
  %56 = getelementptr inbounds i8, ptr %calloc.i, i64 %55
  %wide.load73 = load <4 x i32>, ptr %56, align 4
  %wide.load74 = load <4 x i32>, ptr %25, align 4
  %57 = mul <4 x i32> %wide.load73, %broadcast.splat71
  %58 = add <4 x i32> %wide.load74, %57
  store <4 x i32> %58, ptr %25, align 4
  %indvars.iv.next.i.i.i.i = add nuw nsw i64 %indvars.iv.i.i.i.i, 1
  %exitcond.not.i.i.i.i = icmp eq i64 %indvars.iv.next.i.i.i.i, 500
  br i1 %exitcond.not.i.i.i.i, label %matmuloptnested_mat_mul_k_69.exit.loopexit.i.i.i, label %iter.check

matmuloptnested_mat_mul_k_69.exit.loopexit.i.i.i: ; preds = %vec.epilog.vector.body
  %59 = add nuw nsw i32 %21, 1
  %exitcond.not.i.i26.i = icmp eq i32 %59, 500
  br i1 %exitcond.not.i.i26.i, label %vector.body77, label %tailrec.then.22.i.i.i

vector.body77:                                    ; preds = %matmuloptnested_mat_mul_k_69.exit.loopexit.i.i.i, %vector.body77
  %index78 = phi i64 [ %index.next82, %vector.body77 ], [ 0, %matmuloptnested_mat_mul_k_69.exit.loopexit.i.i.i ]
  %vec.phi = phi i32 [ %75, %vector.body77 ], [ 0, %matmuloptnested_mat_mul_k_69.exit.loopexit.i.i.i ]
  %vec.phi79 = phi i32 [ %76, %vector.body77 ], [ 0, %matmuloptnested_mat_mul_k_69.exit.loopexit.i.i.i ]
  %vec.phi80 = phi i32 [ %77, %vector.body77 ], [ 0, %matmuloptnested_mat_mul_k_69.exit.loopexit.i.i.i ]
  %vec.phi81 = phi i32 [ %78, %vector.body77 ], [ 0, %matmuloptnested_mat_mul_k_69.exit.loopexit.i.i.i ]
  %60 = mul nuw nsw i64 %index78, 2004
  %61 = mul nuw i64 %index78, 2004
  %62 = mul nuw i64 %index78, 2004
  %63 = mul nuw i64 %index78, 2004
  %64 = getelementptr inbounds nuw i8, ptr %7, i64 %60
  %65 = getelementptr inbounds nuw i8, ptr %7, i64 %61
  %66 = getelementptr inbounds nuw i8, ptr %65, i64 2004
  %67 = getelementptr inbounds nuw i8, ptr %7, i64 %62
  %68 = getelementptr inbounds nuw i8, ptr %67, i64 4008
  %69 = getelementptr inbounds nuw i8, ptr %7, i64 %63
  %70 = getelementptr inbounds nuw i8, ptr %69, i64 6012
  %71 = load i32, ptr %64, align 4
  %72 = load i32, ptr %66, align 4
  %73 = load i32, ptr %68, align 4
  %74 = load i32, ptr %70, align 4
  %75 = add i32 %71, %vec.phi
  %76 = add i32 %72, %vec.phi79
  %77 = add i32 %73, %vec.phi80
  %78 = add i32 %74, %vec.phi81
  %index.next82 = add nuw i64 %index78, 4
  %79 = icmp eq i64 %index.next82, 500
  br i1 %79, label %middle.block83, label %vector.body77, !llvm.loop !13

middle.block83:                                   ; preds = %vector.body77
  %bin.rdx = add i32 %76, %75
  %bin.rdx84 = add i32 %77, %bin.rdx
  %bin.rdx85 = add i32 %78, %bin.rdx84
  call void @llvm.lifetime.start.p0(ptr nonnull %3) #12
  call void @llvm.lifetime.start.p0(ptr nonnull %2) #12
  %80 = icmp slt i32 %bin.rdx85, 0
  br i1 %80, label %81, label %84

81:                                               ; preds = %middle.block83
  %82 = getelementptr inbounds nuw i8, ptr %3, i64 1
  store i8 45, ptr %3, align 1, !tbaa !14
  %83 = sub i32 0, %bin.rdx85
  br label %84

84:                                               ; preds = %81, %middle.block83
  %85 = phi ptr [ %82, %81 ], [ %3, %middle.block83 ]
  %86 = phi i64 [ 1, %81 ], [ 0, %middle.block83 ]
  %87 = phi i32 [ %83, %81 ], [ %bin.rdx85, %middle.block83 ]
  br label %88

88:                                               ; preds = %88, %84
  %89 = phi i32 [ %87, %84 ], [ %91, %88 ]
  %90 = phi i64 [ 0, %84 ], [ %96, %88 ]
  %91 = udiv i32 %89, 10
  %92 = mul i32 %91, 246
  %93 = add i32 %92, %89
  %94 = trunc i32 %93 to i8
  %95 = add i8 %94, 48
  %96 = add i64 %90, 1
  %97 = getelementptr inbounds nuw i8, ptr %2, i64 %90
  store i8 %95, ptr %97, align 1, !tbaa !14
  %98 = icmp ult i32 %89, 10
  br i1 %98, label %99, label %88, !llvm.loop !15

99:                                               ; preds = %88
  %100 = add i64 %96, %86
  %101 = icmp ugt i64 %100, 11
  br i1 %101, label %.loopexit.i.i.i, label %102

102:                                              ; preds = %99
  %103 = icmp eq i64 %96, 0
  br i1 %103, label %.loopexit.i.i.i, label %104

104:                                              ; preds = %102
  %105 = icmp ult i64 %96, 8
  br i1 %105, label %.preheader, label %106

106:                                              ; preds = %104
  %107 = icmp ult i64 %96, 64
  br i1 %107, label %139, label %108

108:                                              ; preds = %106
  %109 = and i64 %96, -64
  br label %110

110:                                              ; preds = %110, %108
  %111 = phi i64 [ 0, %108 ], [ %130, %110 ]
  %112 = sub i64 %90, %111
  %113 = getelementptr inbounds nuw i8, ptr %2, i64 %112
  %114 = getelementptr inbounds i8, ptr %113, i64 -15
  %115 = getelementptr inbounds i8, ptr %113, i64 -31
  %116 = getelementptr inbounds i8, ptr %113, i64 -47
  %117 = getelementptr inbounds i8, ptr %113, i64 -63
  %118 = load <16 x i8>, ptr %114, align 1, !tbaa !14
  %119 = load <16 x i8>, ptr %115, align 1, !tbaa !14
  %120 = load <16 x i8>, ptr %116, align 1, !tbaa !14
  %121 = load <16 x i8>, ptr %117, align 1, !tbaa !14
  %122 = shufflevector <16 x i8> %118, <16 x i8> poison, <16 x i32> <i32 15, i32 14, i32 13, i32 12, i32 11, i32 10, i32 9, i32 8, i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %123 = shufflevector <16 x i8> %119, <16 x i8> poison, <16 x i32> <i32 15, i32 14, i32 13, i32 12, i32 11, i32 10, i32 9, i32 8, i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %124 = shufflevector <16 x i8> %120, <16 x i8> poison, <16 x i32> <i32 15, i32 14, i32 13, i32 12, i32 11, i32 10, i32 9, i32 8, i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %125 = shufflevector <16 x i8> %121, <16 x i8> poison, <16 x i32> <i32 15, i32 14, i32 13, i32 12, i32 11, i32 10, i32 9, i32 8, i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %126 = getelementptr inbounds nuw i8, ptr %85, i64 %111
  %127 = getelementptr inbounds nuw i8, ptr %126, i64 16
  %128 = getelementptr inbounds nuw i8, ptr %126, i64 32
  %129 = getelementptr inbounds nuw i8, ptr %126, i64 48
  store <16 x i8> %122, ptr %126, align 1, !tbaa !14
  store <16 x i8> %123, ptr %127, align 1, !tbaa !14
  store <16 x i8> %124, ptr %128, align 1, !tbaa !14
  store <16 x i8> %125, ptr %129, align 1, !tbaa !14
  %130 = add nuw i64 %111, 64
  %131 = icmp eq i64 %130, %109
  br i1 %131, label %132, label %110, !llvm.loop !17

132:                                              ; preds = %110
  %133 = or disjoint i64 %109, %86
  %134 = icmp eq i64 %96, %109
  br i1 %134, label %.loopexit.i.i.i, label %135

135:                                              ; preds = %132
  %136 = and i64 %96, 63
  %137 = and i64 %96, 56
  %138 = icmp eq i64 %137, 0
  br i1 %138, label %.preheader, label %139, !prof !18

139:                                              ; preds = %135, %106
  %140 = phi i64 [ %109, %135 ], [ 0, %106 ]
  %141 = and i64 %96, -8
  br label %142

142:                                              ; preds = %142, %139
  %143 = phi i64 [ %140, %139 ], [ %150, %142 ]
  %144 = sub i64 %90, %143
  %145 = getelementptr inbounds nuw i8, ptr %2, i64 %144
  %146 = getelementptr inbounds i8, ptr %145, i64 -7
  %147 = load <8 x i8>, ptr %146, align 1, !tbaa !14
  %148 = shufflevector <8 x i8> %147, <8 x i8> poison, <8 x i32> <i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %149 = getelementptr inbounds nuw i8, ptr %85, i64 %143
  store <8 x i8> %148, ptr %149, align 1, !tbaa !14
  %150 = add nuw i64 %143, 8
  %151 = icmp eq i64 %150, %141
  br i1 %151, label %152, label %142, !llvm.loop !19

152:                                              ; preds = %142
  %153 = and i64 %96, 7
  %154 = or disjoint i64 %141, %86
  %155 = icmp eq i64 %96, %141
  br i1 %155, label %.loopexit.i.i.i, label %.preheader

.preheader:                                       ; preds = %152, %135, %104
  %.ph = phi i64 [ %153, %152 ], [ %136, %135 ], [ %96, %104 ]
  %.ph92 = phi i64 [ %154, %152 ], [ %133, %135 ], [ %86, %104 ]
  br label %156

156:                                              ; preds = %.preheader, %156
  %157 = phi i64 [ %159, %156 ], [ %.ph, %.preheader ]
  %158 = phi i64 [ %162, %156 ], [ %.ph92, %.preheader ]
  %159 = add i64 %157, -1
  %160 = getelementptr inbounds nuw i8, ptr %2, i64 %159
  %161 = load i8, ptr %160, align 1, !tbaa !14
  %162 = add i64 %158, 1
  %163 = getelementptr inbounds nuw i8, ptr %3, i64 %158
  store i8 %161, ptr %163, align 1, !tbaa !14
  %164 = icmp eq i64 %159, 0
  br i1 %164, label %.loopexit.i.i.i, label %156, !llvm.loop !20

.loopexit.i.i.i:                                  ; preds = %156, %152, %132, %102, %99
  %165 = phi i64 [ 0, %99 ], [ %86, %102 ], [ %154, %152 ], [ %133, %132 ], [ %162, %156 ]
  call void @llvm.lifetime.end.p0(ptr nonnull %2) #12
  %166 = add i64 %165, 1
  %167 = tail call ptr @malloc(i64 noundef %166) #11
  %168 = icmp eq ptr %167, null
  br i1 %168, label %169, label %170

169:                                              ; preds = %.loopexit.i.i.i
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

170:                                              ; preds = %.loopexit.i.i.i
  call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %167, ptr noundef nonnull align 1 %3, i64 noundef %165, i1 noundef false) #12
  %171 = getelementptr inbounds nuw i8, ptr %167, i64 %165
  store i8 0, ptr %171, align 1, !tbaa !14
  call void @llvm.lifetime.end.p0(ptr nonnull %3) #12
  %sext.i = shl i64 %165, 32
  %172 = ashr exact i64 %sext.i, 32
  %173 = add nsw i64 %172, 16
  %174 = icmp ugt i64 %173, 2147483647
  br i1 %174, label %175, label %176

175:                                              ; preds = %170
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.32)
  unreachable

176:                                              ; preds = %170
  %177 = add nsw i64 %172, 17
  %178 = tail call ptr @malloc(i64 noundef %177) #11
  %179 = icmp eq ptr %178, null
  br i1 %179, label %180, label %matmuloptnested__anon_152.exit.i

180:                                              ; preds = %176
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

matmuloptnested__anon_152.exit.i:                 ; preds = %176
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 dereferenceable(16) %178, ptr noundef nonnull align 1 dereferenceable(16) @str.0, i64 noundef 16, i1 noundef false) #12
  %181 = getelementptr inbounds nuw i8, ptr %178, i64 16
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %181, ptr noundef nonnull align 1 %167, i64 noundef %172, i1 noundef false) #12
  %182 = getelementptr inbounds nuw i8, ptr %178, i64 %173
  store i8 0, ptr %182, align 1, !tbaa !14
  tail call void @free(ptr noundef nonnull %167)
  %183 = load ptr, ptr @stdout_buffer, align 8, !tbaa !21
  %184 = icmp eq ptr %183, null
  br i1 %184, label %185, label %196

185:                                              ; preds = %matmuloptnested__anon_152.exit.i
  %186 = tail call dereferenceable_or_null(32) ptr @malloc(i64 noundef 32) #11
  %187 = icmp eq ptr %186, null
  br i1 %187, label %188, label %189

188:                                              ; preds = %185
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

189:                                              ; preds = %185
  store <2 x i64> <i64 8192, i64 0>, ptr %186, align 8, !tbaa !23
  %190 = getelementptr inbounds nuw i8, ptr %186, i64 24
  store i32 1, ptr %190, align 8, !tbaa !25
  %191 = tail call dereferenceable_or_null(8192) ptr @malloc(i64 noundef 8192) #11
  %192 = getelementptr inbounds nuw i8, ptr %186, i64 16
  store ptr %191, ptr %192, align 8, !tbaa !28
  %193 = icmp eq ptr %191, null
  br i1 %193, label %194, label %195

194:                                              ; preds = %189
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

195:                                              ; preds = %189
  store ptr %186, ptr @stdout_buffer, align 8, !tbaa !21
  br label %196

196:                                              ; preds = %195, %matmuloptnested__anon_152.exit.i
  %197 = phi ptr [ %186, %195 ], [ %183, %matmuloptnested__anon_152.exit.i ]
  %.not.i = icmp eq i64 %173, 0
  %198 = getelementptr inbounds nuw i8, ptr %197, i64 8
  br i1 %.not.i, label %199, label %201

199:                                              ; preds = %196
  %200 = load i64, ptr %198, align 8, !tbaa !29
  br label %.loopexit10.i.i.i

201:                                              ; preds = %196
  %202 = getelementptr inbounds nuw i8, ptr %197, i64 16
  %203 = getelementptr inbounds nuw i8, ptr %197, i64 24
  %204 = load i64, ptr %198, align 8, !tbaa !29
  br label %205

205:                                              ; preds = %221, %201
  %206 = phi i64 [ %229, %221 ], [ %204, %201 ]
  %207 = phi i64 [ %231, %221 ], [ %173, %201 ]
  %208 = phi ptr [ %230, %221 ], [ %178, %201 ]
  %209 = load i64, ptr %197, align 8, !tbaa !30
  %210 = icmp eq i64 %206, %209
  %211 = load ptr, ptr %202, align 8, !tbaa !28
  br i1 %210, label %212, label %221

212:                                              ; preds = %205
  %213 = icmp eq ptr %211, null
  %214 = icmp eq i64 %206, 0
  %215 = or i1 %214, %213
  br i1 %215, label %221, label %216

216:                                              ; preds = %212
  %217 = load i32, ptr %203, align 8, !tbaa !25
  %218 = tail call i64 @"\01_write"(i32 noundef %217, ptr noundef nonnull %211, i64 noundef %206) #12
  store i64 0, ptr %198, align 8, !tbaa !29
  %219 = load i64, ptr %197, align 8, !tbaa !30
  %220 = load ptr, ptr %202, align 8, !tbaa !28
  br label %221

221:                                              ; preds = %216, %212, %205
  %222 = phi ptr [ %220, %216 ], [ %211, %212 ], [ %211, %205 ]
  %223 = phi i64 [ 0, %216 ], [ %206, %212 ], [ %206, %205 ]
  %224 = phi i64 [ %219, %216 ], [ %206, %212 ], [ %209, %205 ]
  %225 = sub i64 %224, %223
  %226 = tail call i64 @llvm.umin.i64(i64 %207, i64 %225)
  %227 = getelementptr inbounds nuw i8, ptr %222, i64 %223
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef align 1 %227, ptr noundef align 1 %208, i64 noundef %226, i1 noundef false) #12
  %228 = load i64, ptr %198, align 8, !tbaa !29
  %229 = add i64 %228, %226
  store i64 %229, ptr %198, align 8, !tbaa !29
  %230 = getelementptr inbounds nuw i8, ptr %208, i64 %226
  %231 = sub i64 %207, %226
  %232 = icmp eq i64 %231, 0
  br i1 %232, label %.loopexit10.i.i.i, label %205

.loopexit10.i.i.i:                                ; preds = %221, %199
  %233 = phi i64 [ %200, %199 ], [ %229, %221 ]
  %234 = getelementptr inbounds nuw i8, ptr %197, i64 16
  %235 = getelementptr inbounds nuw i8, ptr %197, i64 24
  br label %236

236:                                              ; preds = %257, %.loopexit10.i.i.i
  %237 = phi i64 [ %233, %.loopexit10.i.i.i ], [ %263, %257 ]
  %238 = phi ptr [ @.str.1, %.loopexit10.i.i.i ], [ %264, %257 ]
  %239 = load i64, ptr %197, align 8, !tbaa !30
  %240 = icmp eq i64 %237, %239
  %241 = load ptr, ptr %234, align 8, !tbaa !28
  br i1 %240, label %246, label %.thread.i.i.i

.thread.i.i.i:                                    ; preds = %236
  %242 = getelementptr inbounds nuw i8, ptr %241, i64 %237
  %243 = load i8, ptr %238, align 1
  store i8 %243, ptr %242, align 1
  %244 = load i64, ptr %198, align 8, !tbaa !29
  %245 = add i64 %244, 1
  store i64 %245, ptr %198, align 8, !tbaa !29
  br label %matmuloptnested_main.exit

246:                                              ; preds = %236
  %247 = icmp eq ptr %241, null
  %248 = icmp eq i64 %237, 0
  %249 = or i1 %248, %247
  br i1 %249, label %257, label %250

250:                                              ; preds = %246
  %251 = load i32, ptr %235, align 8, !tbaa !25
  %252 = tail call i64 @"\01_write"(i32 noundef %251, ptr noundef nonnull %241, i64 noundef %237) #12
  store i64 0, ptr %198, align 8, !tbaa !29
  %253 = load i64, ptr %197, align 8, !tbaa !30
  %254 = load ptr, ptr %234, align 8, !tbaa !28
  %255 = icmp ne i64 %253, 0
  %256 = zext i1 %255 to i64
  br label %257

257:                                              ; preds = %250, %246
  %258 = phi ptr [ %254, %250 ], [ %241, %246 ]
  %259 = phi i64 [ 0, %250 ], [ %237, %246 ]
  %260 = phi i64 [ %256, %250 ], [ 0, %246 ]
  %261 = getelementptr inbounds nuw i8, ptr %258, i64 %259
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef align 1 %261, ptr noundef align 1 %238, i64 noundef %260, i1 noundef false) #12
  %262 = load i64, ptr %198, align 8, !tbaa !29
  %263 = add i64 %262, %260
  store i64 %263, ptr %198, align 8, !tbaa !29
  %264 = getelementptr inbounds nuw i8, ptr %238, i64 %260
  %265 = icmp eq i64 %260, 0
  br i1 %265, label %236, label %matmuloptnested_main.exit

matmuloptnested_main.exit:                        ; preds = %257, %.thread.i.i.i
  tail call void @free(ptr noundef nonnull %178)
  tail call void @free(ptr noundef nonnull %7)
  tail call void @free(ptr noundef nonnull %calloc.i)
  tail call void @free(ptr noundef nonnull %calloc71.i)
  %266 = load ptr, ptr @stdout_buffer, align 8, !tbaa !21
  %267 = icmp eq ptr %266, null
  br i1 %267, label %268, label %279

268:                                              ; preds = %matmuloptnested_main.exit
  %269 = tail call dereferenceable_or_null(32) ptr @malloc(i64 noundef 32) #11
  %270 = icmp eq ptr %269, null
  br i1 %270, label %271, label %272

271:                                              ; preds = %268
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

272:                                              ; preds = %268
  store <2 x i64> <i64 8192, i64 0>, ptr %269, align 8, !tbaa !23
  %273 = getelementptr inbounds nuw i8, ptr %269, i64 24
  store i32 1, ptr %273, align 8, !tbaa !25
  %274 = tail call dereferenceable_or_null(8192) ptr @malloc(i64 noundef 8192) #11
  %275 = getelementptr inbounds nuw i8, ptr %269, i64 16
  store ptr %274, ptr %275, align 8, !tbaa !28
  %276 = icmp eq ptr %274, null
  br i1 %276, label %277, label %278

277:                                              ; preds = %272
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

278:                                              ; preds = %272
  store ptr %269, ptr @stdout_buffer, align 8, !tbaa !21
  br label %283

279:                                              ; preds = %matmuloptnested_main.exit
  %280 = getelementptr inbounds nuw i8, ptr %266, i64 16
  %281 = load ptr, ptr %280, align 8, !tbaa !28
  %282 = icmp eq ptr %281, null
  br i1 %282, label %mml_sys_flush.exit, label %283

283:                                              ; preds = %279, %278
  %284 = phi ptr [ %269, %278 ], [ %266, %279 ]
  %285 = phi ptr [ %274, %278 ], [ %281, %279 ]
  %286 = getelementptr inbounds nuw i8, ptr %284, i64 8
  %287 = load i64, ptr %286, align 8, !tbaa !29
  %288 = icmp eq i64 %287, 0
  br i1 %288, label %mml_sys_flush.exit, label %289

289:                                              ; preds = %283
  %290 = getelementptr inbounds nuw i8, ptr %284, i64 24
  %291 = load i32, ptr %290, align 8, !tbaa !25
  %292 = tail call i64 @"\01_write"(i32 noundef %291, ptr noundef nonnull %285, i64 noundef %287) #12
  store i64 0, ptr %286, align 8, !tbaa !29
  br label %mml_sys_flush.exit

mml_sys_flush.exit:                               ; preds = %279, %283, %289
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
