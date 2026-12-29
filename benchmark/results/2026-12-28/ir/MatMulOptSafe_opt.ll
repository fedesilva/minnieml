; ModuleID = 'MatMulOptSafe_opt.bc'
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
  %calloc74.i = tail call dereferenceable_or_null(1000000) ptr @calloc(i64 1, i64 1000000)
  %4 = icmp eq ptr %calloc74.i, null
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
  br i1 %8, label %10, label %matmuloptsafe_array_set__instance_15.exit.i.i.i

9:                                                ; preds = %visit.i.i.preheader.i
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

10:                                               ; preds = %visit.i.i1.preheader.i
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

matmuloptsafe_array_set__instance_15.exit.i.i.i:  ; preds = %visit.i.i1.preheader.i, %matmuloptsafe_array_set__instance_15.exit.i.i.i
  %indvars.iv.i.i15.i = phi i64 [ %indvars.iv.next.i.i16.i, %matmuloptsafe_array_set__instance_15.exit.i.i.i ], [ 0, %visit.i.i1.preheader.i ]
  %11 = phi i32 [ %13, %matmuloptsafe_array_set__instance_15.exit.i.i.i ], [ 42, %visit.i.i1.preheader.i ]
  %12 = mul i32 %11, 25173
  %13 = add i32 %12, 13849
  %.lhs.trunc.i.i = trunc i32 %13 to i16
  %14 = urem i16 %.lhs.trunc.i.i, 100
  %.zext.i.i = zext nneg i16 %14 to i32
  %15 = add nsw i32 %.zext.i.i, -50
  %slot.i.i.i.i = getelementptr inbounds nuw [4 x i8], ptr %calloc74.i, i64 %indvars.iv.i.i15.i
  store i32 %15, ptr %slot.i.i.i.i, align 4
  %indvars.iv.next.i.i16.i = add nuw nsw i64 %indvars.iv.i.i15.i, 1
  %exitcond.not.i.i17.i = icmp eq i64 %indvars.iv.next.i.i16.i, 250000
  br i1 %exitcond.not.i.i17.i, label %matmuloptsafe_array_set__instance_15.exit.i.i18.i, label %matmuloptsafe_array_set__instance_15.exit.i.i.i

matmuloptsafe_array_set__instance_15.exit.i.i18.i: ; preds = %matmuloptsafe_array_set__instance_15.exit.i.i.i, %matmuloptsafe_array_set__instance_15.exit.i.i18.i
  %indvars.iv.i.i19.i = phi i64 [ %indvars.iv.next.i.i23.i, %matmuloptsafe_array_set__instance_15.exit.i.i18.i ], [ 0, %matmuloptsafe_array_set__instance_15.exit.i.i.i ]
  %16 = phi i32 [ %18, %matmuloptsafe_array_set__instance_15.exit.i.i18.i ], [ 1337, %matmuloptsafe_array_set__instance_15.exit.i.i.i ]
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
  br i1 %exitcond.not.i.i24.i, label %matmuloptsafe_array_set__instance_15.exit.i.i26.preheader.i, label %matmuloptsafe_array_set__instance_15.exit.i.i18.i

matmuloptsafe_array_set__instance_15.exit.i.i26.preheader.i: ; preds = %matmuloptsafe_array_set__instance_15.exit.i.i18.i
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 4 dereferenceable(1000000) %7, i8 0, i64 1000000, i1 false)
  br label %tailrec.then.22.i.i.i

tailrec.then.22.i.i.i:                            ; preds = %matmuloptsafe_mat_mul_k_69.exit.loopexit.i.i.i, %matmuloptsafe_array_set__instance_15.exit.i.i26.preheader.i
  %21 = phi i32 [ %52, %matmuloptsafe_mat_mul_k_69.exit.loopexit.i.i.i ], [ 0, %matmuloptsafe_array_set__instance_15.exit.i.i26.preheader.i ]
  %22 = mul nuw nsw i32 %21, 500
  %23 = zext nneg i32 %22 to i64
  %24 = getelementptr inbounds nuw [4 x i8], ptr %7, i64 %23
  %25 = getelementptr inbounds nuw i8, ptr %24, i64 1984
  br label %iter.check

iter.check:                                       ; preds = %vec.epilog.vector.body, %tailrec.then.22.i.i.i
  %indvars.iv.i.i.i.i = phi i64 [ 0, %tailrec.then.22.i.i.i ], [ %indvars.iv.next.i.i.i.i, %vec.epilog.vector.body ]
  %26 = trunc nsw i64 %indvars.iv.i.i.i.i to i32
  %27 = add nuw nsw i32 %22, %26
  %28 = zext nneg i32 %27 to i64
  %slot.i.us.i.i.i.i = getelementptr inbounds nuw [4 x i8], ptr %calloc74.i, i64 %28
  %old.i.us.i.i.i.i = load i32, ptr %slot.i.us.i.i.i.i, align 4
  %slot.i.i.us.i.i.i.idx.i = mul nuw nsw i64 %indvars.iv.i.i.i.i, 2000
  %invariant.gep.i = getelementptr inbounds nuw i8, ptr %calloc.i, i64 %slot.i.i.us.i.i.i.idx.i
  %broadcast.splatinsert = insertelement <4 x i32> poison, i32 %old.i.us.i.i.i.i, i64 0
  %broadcast.splat = shufflevector <4 x i32> %broadcast.splatinsert, <4 x i32> poison, <4 x i32> zeroinitializer
  br label %vector.body

vector.body:                                      ; preds = %vector.body, %iter.check
  %index = phi i64 [ 0, %iter.check ], [ %index.next, %vector.body ]
  %29 = trunc i64 %index to i32
  %30 = add nuw nsw i32 %22, %29
  %31 = getelementptr inbounds nuw [4 x i8], ptr %invariant.gep.i, i64 %index
  %32 = getelementptr inbounds nuw i8, ptr %31, i64 16
  %33 = getelementptr inbounds nuw i8, ptr %31, i64 32
  %34 = getelementptr inbounds nuw i8, ptr %31, i64 48
  %wide.load = load <4 x i32>, ptr %31, align 4
  %wide.load63 = load <4 x i32>, ptr %32, align 4
  %wide.load64 = load <4 x i32>, ptr %33, align 4
  %wide.load65 = load <4 x i32>, ptr %34, align 4
  %35 = zext nneg i32 %30 to i64
  %36 = getelementptr inbounds nuw [4 x i8], ptr %7, i64 %35
  %37 = getelementptr inbounds nuw i8, ptr %36, i64 16
  %38 = getelementptr inbounds nuw i8, ptr %36, i64 32
  %39 = getelementptr inbounds nuw i8, ptr %36, i64 48
  %wide.load66 = load <4 x i32>, ptr %36, align 4
  %wide.load67 = load <4 x i32>, ptr %37, align 4
  %wide.load68 = load <4 x i32>, ptr %38, align 4
  %wide.load69 = load <4 x i32>, ptr %39, align 4
  %40 = mul <4 x i32> %wide.load, %broadcast.splat
  %41 = mul <4 x i32> %wide.load63, %broadcast.splat
  %42 = mul <4 x i32> %wide.load64, %broadcast.splat
  %43 = mul <4 x i32> %wide.load65, %broadcast.splat
  %44 = add <4 x i32> %wide.load66, %40
  %45 = add <4 x i32> %wide.load67, %41
  %46 = add <4 x i32> %wide.load68, %42
  %47 = add <4 x i32> %wide.load69, %43
  store <4 x i32> %44, ptr %36, align 4
  store <4 x i32> %45, ptr %37, align 4
  store <4 x i32> %46, ptr %38, align 4
  store <4 x i32> %47, ptr %39, align 4
  %index.next = add nuw i64 %index, 16
  %48 = icmp eq i64 %index.next, 496
  br i1 %48, label %vec.epilog.vector.body, label %vector.body, !llvm.loop !10

vec.epilog.vector.body:                           ; preds = %vector.body
  %broadcast.splatinsert70 = insertelement <4 x i32> poison, i32 %old.i.us.i.i.i.i, i64 0
  %broadcast.splat71 = shufflevector <4 x i32> %broadcast.splatinsert70, <4 x i32> poison, <4 x i32> zeroinitializer
  %49 = getelementptr inbounds nuw i8, ptr %invariant.gep.i, i64 1984
  %wide.load73 = load <4 x i32>, ptr %49, align 4
  %wide.load74 = load <4 x i32>, ptr %25, align 4
  %50 = mul <4 x i32> %wide.load73, %broadcast.splat71
  %51 = add <4 x i32> %wide.load74, %50
  store <4 x i32> %51, ptr %25, align 4
  %indvars.iv.next.i.i.i.i = add nuw nsw i64 %indvars.iv.i.i.i.i, 1
  %exitcond49.not.i.i.i.i = icmp eq i64 %indvars.iv.next.i.i.i.i, 500
  br i1 %exitcond49.not.i.i.i.i, label %matmuloptsafe_mat_mul_k_69.exit.loopexit.i.i.i, label %iter.check

matmuloptsafe_mat_mul_k_69.exit.loopexit.i.i.i:   ; preds = %vec.epilog.vector.body
  %52 = add nuw nsw i32 %21, 1
  %exitcond.not.i14.i.i = icmp eq i32 %52, 500
  br i1 %exitcond.not.i14.i.i, label %vector.body78, label %tailrec.then.22.i.i.i

vector.body78:                                    ; preds = %matmuloptsafe_mat_mul_k_69.exit.loopexit.i.i.i, %vector.body78
  %index79 = phi i64 [ %index.next83, %vector.body78 ], [ 0, %matmuloptsafe_mat_mul_k_69.exit.loopexit.i.i.i ]
  %vec.phi = phi i32 [ %72, %vector.body78 ], [ 0, %matmuloptsafe_mat_mul_k_69.exit.loopexit.i.i.i ]
  %vec.phi80 = phi i32 [ %73, %vector.body78 ], [ 0, %matmuloptsafe_mat_mul_k_69.exit.loopexit.i.i.i ]
  %vec.phi81 = phi i32 [ %74, %vector.body78 ], [ 0, %matmuloptsafe_mat_mul_k_69.exit.loopexit.i.i.i ]
  %vec.phi82 = phi i32 [ %75, %vector.body78 ], [ 0, %matmuloptsafe_mat_mul_k_69.exit.loopexit.i.i.i ]
  %53 = mul i64 %index79, 501
  %54 = mul i64 %index79, 501
  %55 = add i64 %54, 501
  %56 = mul i64 %index79, 501
  %57 = add i64 %56, 1002
  %58 = mul i64 %index79, 501
  %59 = add i64 %58, 1503
  %60 = and i64 %53, 4294967292
  %61 = and i64 %55, 4294967293
  %62 = and i64 %57, 4294967294
  %63 = and i64 %59, 4294967295
  %64 = getelementptr inbounds nuw [4 x i8], ptr %7, i64 %60
  %65 = getelementptr inbounds nuw [4 x i8], ptr %7, i64 %61
  %66 = getelementptr inbounds nuw [4 x i8], ptr %7, i64 %62
  %67 = getelementptr inbounds nuw [4 x i8], ptr %7, i64 %63
  %68 = load i32, ptr %64, align 4
  %69 = load i32, ptr %65, align 4
  %70 = load i32, ptr %66, align 4
  %71 = load i32, ptr %67, align 4
  %72 = add i32 %68, %vec.phi
  %73 = add i32 %69, %vec.phi80
  %74 = add i32 %70, %vec.phi81
  %75 = add i32 %71, %vec.phi82
  %index.next83 = add nuw i64 %index79, 4
  %76 = icmp eq i64 %index.next83, 500
  br i1 %76, label %middle.block84, label %vector.body78, !llvm.loop !13

middle.block84:                                   ; preds = %vector.body78
  %bin.rdx = add i32 %73, %72
  %bin.rdx85 = add i32 %74, %bin.rdx
  %bin.rdx86 = add i32 %75, %bin.rdx85
  call void @llvm.lifetime.start.p0(ptr nonnull %3) #12
  call void @llvm.lifetime.start.p0(ptr nonnull %2) #12
  %77 = icmp slt i32 %bin.rdx86, 0
  br i1 %77, label %78, label %81

78:                                               ; preds = %middle.block84
  %79 = getelementptr inbounds nuw i8, ptr %3, i64 1
  store i8 45, ptr %3, align 1, !tbaa !14
  %80 = sub i32 0, %bin.rdx86
  br label %81

81:                                               ; preds = %78, %middle.block84
  %82 = phi ptr [ %79, %78 ], [ %3, %middle.block84 ]
  %83 = phi i64 [ 1, %78 ], [ 0, %middle.block84 ]
  %84 = phi i32 [ %80, %78 ], [ %bin.rdx86, %middle.block84 ]
  br label %85

85:                                               ; preds = %85, %81
  %86 = phi i32 [ %84, %81 ], [ %88, %85 ]
  %87 = phi i64 [ 0, %81 ], [ %93, %85 ]
  %88 = udiv i32 %86, 10
  %89 = mul i32 %88, 246
  %90 = add i32 %89, %86
  %91 = trunc i32 %90 to i8
  %92 = add i8 %91, 48
  %93 = add i64 %87, 1
  %94 = getelementptr inbounds nuw i8, ptr %2, i64 %87
  store i8 %92, ptr %94, align 1, !tbaa !14
  %95 = icmp ult i32 %86, 10
  br i1 %95, label %96, label %85, !llvm.loop !15

96:                                               ; preds = %85
  %97 = add i64 %93, %83
  %98 = icmp ugt i64 %97, 11
  br i1 %98, label %.loopexit.i.i.i, label %99

99:                                               ; preds = %96
  %100 = icmp eq i64 %93, 0
  br i1 %100, label %.loopexit.i.i.i, label %101

101:                                              ; preds = %99
  %102 = icmp ult i64 %93, 8
  br i1 %102, label %.preheader, label %103

103:                                              ; preds = %101
  %104 = icmp ult i64 %93, 64
  br i1 %104, label %136, label %105

105:                                              ; preds = %103
  %106 = and i64 %93, -64
  br label %107

107:                                              ; preds = %107, %105
  %108 = phi i64 [ 0, %105 ], [ %127, %107 ]
  %109 = sub i64 %87, %108
  %110 = getelementptr inbounds nuw i8, ptr %2, i64 %109
  %111 = getelementptr inbounds i8, ptr %110, i64 -15
  %112 = getelementptr inbounds i8, ptr %110, i64 -31
  %113 = getelementptr inbounds i8, ptr %110, i64 -47
  %114 = getelementptr inbounds i8, ptr %110, i64 -63
  %115 = load <16 x i8>, ptr %111, align 1, !tbaa !14
  %116 = load <16 x i8>, ptr %112, align 1, !tbaa !14
  %117 = load <16 x i8>, ptr %113, align 1, !tbaa !14
  %118 = load <16 x i8>, ptr %114, align 1, !tbaa !14
  %119 = shufflevector <16 x i8> %115, <16 x i8> poison, <16 x i32> <i32 15, i32 14, i32 13, i32 12, i32 11, i32 10, i32 9, i32 8, i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %120 = shufflevector <16 x i8> %116, <16 x i8> poison, <16 x i32> <i32 15, i32 14, i32 13, i32 12, i32 11, i32 10, i32 9, i32 8, i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %121 = shufflevector <16 x i8> %117, <16 x i8> poison, <16 x i32> <i32 15, i32 14, i32 13, i32 12, i32 11, i32 10, i32 9, i32 8, i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %122 = shufflevector <16 x i8> %118, <16 x i8> poison, <16 x i32> <i32 15, i32 14, i32 13, i32 12, i32 11, i32 10, i32 9, i32 8, i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %123 = getelementptr inbounds nuw i8, ptr %82, i64 %108
  %124 = getelementptr inbounds nuw i8, ptr %123, i64 16
  %125 = getelementptr inbounds nuw i8, ptr %123, i64 32
  %126 = getelementptr inbounds nuw i8, ptr %123, i64 48
  store <16 x i8> %119, ptr %123, align 1, !tbaa !14
  store <16 x i8> %120, ptr %124, align 1, !tbaa !14
  store <16 x i8> %121, ptr %125, align 1, !tbaa !14
  store <16 x i8> %122, ptr %126, align 1, !tbaa !14
  %127 = add nuw i64 %108, 64
  %128 = icmp eq i64 %127, %106
  br i1 %128, label %129, label %107, !llvm.loop !17

129:                                              ; preds = %107
  %130 = or disjoint i64 %106, %83
  %131 = icmp eq i64 %93, %106
  br i1 %131, label %.loopexit.i.i.i, label %132

132:                                              ; preds = %129
  %133 = and i64 %93, 63
  %134 = and i64 %93, 56
  %135 = icmp eq i64 %134, 0
  br i1 %135, label %.preheader, label %136, !prof !18

136:                                              ; preds = %132, %103
  %137 = phi i64 [ %106, %132 ], [ 0, %103 ]
  %138 = and i64 %93, -8
  br label %139

139:                                              ; preds = %139, %136
  %140 = phi i64 [ %137, %136 ], [ %147, %139 ]
  %141 = sub i64 %87, %140
  %142 = getelementptr inbounds nuw i8, ptr %2, i64 %141
  %143 = getelementptr inbounds i8, ptr %142, i64 -7
  %144 = load <8 x i8>, ptr %143, align 1, !tbaa !14
  %145 = shufflevector <8 x i8> %144, <8 x i8> poison, <8 x i32> <i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %146 = getelementptr inbounds nuw i8, ptr %82, i64 %140
  store <8 x i8> %145, ptr %146, align 1, !tbaa !14
  %147 = add nuw i64 %140, 8
  %148 = icmp eq i64 %147, %138
  br i1 %148, label %149, label %139, !llvm.loop !19

149:                                              ; preds = %139
  %150 = and i64 %93, 7
  %151 = or disjoint i64 %138, %83
  %152 = icmp eq i64 %93, %138
  br i1 %152, label %.loopexit.i.i.i, label %.preheader

.preheader:                                       ; preds = %149, %132, %101
  %.ph = phi i64 [ %150, %149 ], [ %133, %132 ], [ %93, %101 ]
  %.ph93 = phi i64 [ %151, %149 ], [ %130, %132 ], [ %83, %101 ]
  br label %153

153:                                              ; preds = %.preheader, %153
  %154 = phi i64 [ %156, %153 ], [ %.ph, %.preheader ]
  %155 = phi i64 [ %159, %153 ], [ %.ph93, %.preheader ]
  %156 = add i64 %154, -1
  %157 = getelementptr inbounds nuw i8, ptr %2, i64 %156
  %158 = load i8, ptr %157, align 1, !tbaa !14
  %159 = add i64 %155, 1
  %160 = getelementptr inbounds nuw i8, ptr %3, i64 %155
  store i8 %158, ptr %160, align 1, !tbaa !14
  %161 = icmp eq i64 %156, 0
  br i1 %161, label %.loopexit.i.i.i, label %153, !llvm.loop !20

.loopexit.i.i.i:                                  ; preds = %153, %149, %129, %99, %96
  %162 = phi i64 [ 0, %96 ], [ %83, %99 ], [ %151, %149 ], [ %130, %129 ], [ %159, %153 ]
  call void @llvm.lifetime.end.p0(ptr nonnull %2) #12
  %163 = add i64 %162, 1
  %164 = tail call ptr @malloc(i64 noundef %163) #11
  %165 = icmp eq ptr %164, null
  br i1 %165, label %166, label %167

166:                                              ; preds = %.loopexit.i.i.i
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

167:                                              ; preds = %.loopexit.i.i.i
  call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %164, ptr noundef nonnull align 1 %3, i64 noundef %162, i1 noundef false) #12
  %168 = getelementptr inbounds nuw i8, ptr %164, i64 %162
  store i8 0, ptr %168, align 1, !tbaa !14
  call void @llvm.lifetime.end.p0(ptr nonnull %3) #12
  %sext.i = shl i64 %162, 32
  %169 = ashr exact i64 %sext.i, 32
  %170 = add nsw i64 %169, 16
  %171 = icmp ugt i64 %170, 2147483647
  br i1 %171, label %172, label %173

172:                                              ; preds = %167
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.32)
  unreachable

173:                                              ; preds = %167
  %174 = add nsw i64 %169, 17
  %175 = tail call ptr @malloc(i64 noundef %174) #11
  %176 = icmp eq ptr %175, null
  br i1 %176, label %177, label %matmuloptsafe__anon_152.exit.i

177:                                              ; preds = %173
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

matmuloptsafe__anon_152.exit.i:                   ; preds = %173
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 dereferenceable(16) %175, ptr noundef nonnull align 1 dereferenceable(16) @str.0, i64 noundef 16, i1 noundef false) #12
  %178 = getelementptr inbounds nuw i8, ptr %175, i64 16
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %178, ptr noundef nonnull align 1 %164, i64 noundef %169, i1 noundef false) #12
  %179 = getelementptr inbounds nuw i8, ptr %175, i64 %170
  store i8 0, ptr %179, align 1, !tbaa !14
  tail call void @free(ptr noundef nonnull %164)
  %180 = load ptr, ptr @stdout_buffer, align 8, !tbaa !21
  %181 = icmp eq ptr %180, null
  br i1 %181, label %182, label %193

182:                                              ; preds = %matmuloptsafe__anon_152.exit.i
  %183 = tail call dereferenceable_or_null(32) ptr @malloc(i64 noundef 32) #11
  %184 = icmp eq ptr %183, null
  br i1 %184, label %185, label %186

185:                                              ; preds = %182
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

186:                                              ; preds = %182
  store <2 x i64> <i64 8192, i64 0>, ptr %183, align 8, !tbaa !23
  %187 = getelementptr inbounds nuw i8, ptr %183, i64 24
  store i32 1, ptr %187, align 8, !tbaa !25
  %188 = tail call dereferenceable_or_null(8192) ptr @malloc(i64 noundef 8192) #11
  %189 = getelementptr inbounds nuw i8, ptr %183, i64 16
  store ptr %188, ptr %189, align 8, !tbaa !28
  %190 = icmp eq ptr %188, null
  br i1 %190, label %191, label %192

191:                                              ; preds = %186
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

192:                                              ; preds = %186
  store ptr %183, ptr @stdout_buffer, align 8, !tbaa !21
  br label %193

193:                                              ; preds = %192, %matmuloptsafe__anon_152.exit.i
  %194 = phi ptr [ %183, %192 ], [ %180, %matmuloptsafe__anon_152.exit.i ]
  %.not.i = icmp eq i64 %170, 0
  %195 = getelementptr inbounds nuw i8, ptr %194, i64 8
  br i1 %.not.i, label %196, label %198

196:                                              ; preds = %193
  %197 = load i64, ptr %195, align 8, !tbaa !29
  br label %.loopexit10.i.i.i

198:                                              ; preds = %193
  %199 = getelementptr inbounds nuw i8, ptr %194, i64 16
  %200 = getelementptr inbounds nuw i8, ptr %194, i64 24
  %201 = load i64, ptr %195, align 8, !tbaa !29
  br label %202

202:                                              ; preds = %218, %198
  %203 = phi i64 [ %226, %218 ], [ %201, %198 ]
  %204 = phi i64 [ %228, %218 ], [ %170, %198 ]
  %205 = phi ptr [ %227, %218 ], [ %175, %198 ]
  %206 = load i64, ptr %194, align 8, !tbaa !30
  %207 = icmp eq i64 %203, %206
  %208 = load ptr, ptr %199, align 8, !tbaa !28
  br i1 %207, label %209, label %218

209:                                              ; preds = %202
  %210 = icmp eq ptr %208, null
  %211 = icmp eq i64 %203, 0
  %212 = or i1 %211, %210
  br i1 %212, label %218, label %213

213:                                              ; preds = %209
  %214 = load i32, ptr %200, align 8, !tbaa !25
  %215 = tail call i64 @"\01_write"(i32 noundef %214, ptr noundef nonnull %208, i64 noundef %203) #12
  store i64 0, ptr %195, align 8, !tbaa !29
  %216 = load i64, ptr %194, align 8, !tbaa !30
  %217 = load ptr, ptr %199, align 8, !tbaa !28
  br label %218

218:                                              ; preds = %213, %209, %202
  %219 = phi ptr [ %217, %213 ], [ %208, %209 ], [ %208, %202 ]
  %220 = phi i64 [ 0, %213 ], [ %203, %209 ], [ %203, %202 ]
  %221 = phi i64 [ %216, %213 ], [ %203, %209 ], [ %206, %202 ]
  %222 = sub i64 %221, %220
  %223 = tail call i64 @llvm.umin.i64(i64 %204, i64 %222)
  %224 = getelementptr inbounds nuw i8, ptr %219, i64 %220
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef align 1 %224, ptr noundef align 1 %205, i64 noundef %223, i1 noundef false) #12
  %225 = load i64, ptr %195, align 8, !tbaa !29
  %226 = add i64 %225, %223
  store i64 %226, ptr %195, align 8, !tbaa !29
  %227 = getelementptr inbounds nuw i8, ptr %205, i64 %223
  %228 = sub i64 %204, %223
  %229 = icmp eq i64 %228, 0
  br i1 %229, label %.loopexit10.i.i.i, label %202

.loopexit10.i.i.i:                                ; preds = %218, %196
  %230 = phi i64 [ %197, %196 ], [ %226, %218 ]
  %231 = getelementptr inbounds nuw i8, ptr %194, i64 16
  %232 = getelementptr inbounds nuw i8, ptr %194, i64 24
  br label %233

233:                                              ; preds = %254, %.loopexit10.i.i.i
  %234 = phi i64 [ %230, %.loopexit10.i.i.i ], [ %260, %254 ]
  %235 = phi ptr [ @.str.1, %.loopexit10.i.i.i ], [ %261, %254 ]
  %236 = load i64, ptr %194, align 8, !tbaa !30
  %237 = icmp eq i64 %234, %236
  %238 = load ptr, ptr %231, align 8, !tbaa !28
  br i1 %237, label %243, label %.thread.i.i.i

.thread.i.i.i:                                    ; preds = %233
  %239 = getelementptr inbounds nuw i8, ptr %238, i64 %234
  %240 = load i8, ptr %235, align 1
  store i8 %240, ptr %239, align 1
  %241 = load i64, ptr %195, align 8, !tbaa !29
  %242 = add i64 %241, 1
  store i64 %242, ptr %195, align 8, !tbaa !29
  br label %matmuloptsafe_main.exit

243:                                              ; preds = %233
  %244 = icmp eq ptr %238, null
  %245 = icmp eq i64 %234, 0
  %246 = or i1 %245, %244
  br i1 %246, label %254, label %247

247:                                              ; preds = %243
  %248 = load i32, ptr %232, align 8, !tbaa !25
  %249 = tail call i64 @"\01_write"(i32 noundef %248, ptr noundef nonnull %238, i64 noundef %234) #12
  store i64 0, ptr %195, align 8, !tbaa !29
  %250 = load i64, ptr %194, align 8, !tbaa !30
  %251 = load ptr, ptr %231, align 8, !tbaa !28
  %252 = icmp ne i64 %250, 0
  %253 = zext i1 %252 to i64
  br label %254

254:                                              ; preds = %247, %243
  %255 = phi ptr [ %251, %247 ], [ %238, %243 ]
  %256 = phi i64 [ 0, %247 ], [ %234, %243 ]
  %257 = phi i64 [ %253, %247 ], [ 0, %243 ]
  %258 = getelementptr inbounds nuw i8, ptr %255, i64 %256
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef align 1 %258, ptr noundef align 1 %235, i64 noundef %257, i1 noundef false) #12
  %259 = load i64, ptr %195, align 8, !tbaa !29
  %260 = add i64 %259, %257
  store i64 %260, ptr %195, align 8, !tbaa !29
  %261 = getelementptr inbounds nuw i8, ptr %235, i64 %257
  %262 = icmp eq i64 %257, 0
  br i1 %262, label %233, label %matmuloptsafe_main.exit

matmuloptsafe_main.exit:                          ; preds = %254, %.thread.i.i.i
  tail call void @free(ptr noundef nonnull %175)
  tail call void @free(ptr noundef nonnull %7)
  tail call void @free(ptr noundef nonnull %calloc.i)
  tail call void @free(ptr noundef nonnull %calloc74.i)
  %263 = load ptr, ptr @stdout_buffer, align 8, !tbaa !21
  %264 = icmp eq ptr %263, null
  br i1 %264, label %265, label %276

265:                                              ; preds = %matmuloptsafe_main.exit
  %266 = tail call dereferenceable_or_null(32) ptr @malloc(i64 noundef 32) #11
  %267 = icmp eq ptr %266, null
  br i1 %267, label %268, label %269

268:                                              ; preds = %265
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

269:                                              ; preds = %265
  store <2 x i64> <i64 8192, i64 0>, ptr %266, align 8, !tbaa !23
  %270 = getelementptr inbounds nuw i8, ptr %266, i64 24
  store i32 1, ptr %270, align 8, !tbaa !25
  %271 = tail call dereferenceable_or_null(8192) ptr @malloc(i64 noundef 8192) #11
  %272 = getelementptr inbounds nuw i8, ptr %266, i64 16
  store ptr %271, ptr %272, align 8, !tbaa !28
  %273 = icmp eq ptr %271, null
  br i1 %273, label %274, label %275

274:                                              ; preds = %269
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

275:                                              ; preds = %269
  store ptr %266, ptr @stdout_buffer, align 8, !tbaa !21
  br label %280

276:                                              ; preds = %matmuloptsafe_main.exit
  %277 = getelementptr inbounds nuw i8, ptr %263, i64 16
  %278 = load ptr, ptr %277, align 8, !tbaa !28
  %279 = icmp eq ptr %278, null
  br i1 %279, label %mml_sys_flush.exit, label %280

280:                                              ; preds = %276, %275
  %281 = phi ptr [ %266, %275 ], [ %263, %276 ]
  %282 = phi ptr [ %271, %275 ], [ %278, %276 ]
  %283 = getelementptr inbounds nuw i8, ptr %281, i64 8
  %284 = load i64, ptr %283, align 8, !tbaa !29
  %285 = icmp eq i64 %284, 0
  br i1 %285, label %mml_sys_flush.exit, label %286

286:                                              ; preds = %280
  %287 = getelementptr inbounds nuw i8, ptr %281, i64 24
  %288 = load i32, ptr %287, align 8, !tbaa !25
  %289 = tail call i64 @"\01_write"(i32 noundef %288, ptr noundef nonnull %282, i64 noundef %284) #12
  store i64 0, ptr %283, align 8, !tbaa !29
  br label %mml_sys_flush.exit

mml_sys_flush.exit:                               ; preds = %276, %280, %286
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
