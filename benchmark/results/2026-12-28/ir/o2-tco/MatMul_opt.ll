; ModuleID = 'MatMul_opt.bc'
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
  %calloc73.i = tail call dereferenceable_or_null(1000000) ptr @calloc(i64 1, i64 1000000)
  %5 = icmp eq ptr %calloc73.i, null
  br i1 %5, label %8, label %visit.i.i1.preheader.i

6:                                                ; preds = %entry
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

visit.i.i1.preheader.i:                           ; preds = %visit.i.i.preheader.i
  %calloc.i = tail call dereferenceable_or_null(1000000) ptr @calloc(i64 1, i64 1000000)
  %7 = icmp eq ptr %calloc.i, null
  br i1 %7, label %9, label %tailrec.then.9.i.i.i

8:                                                ; preds = %visit.i.i.preheader.i
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

9:                                                ; preds = %visit.i.i1.preheader.i
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

tailrec.then.9.i.i.i:                             ; preds = %visit.i.i1.preheader.i, %tailrec.then.9.i.i.i
  %indvars.iv.i.i15.i = phi i64 [ %indvars.iv.next.i.i16.i, %tailrec.then.9.i.i.i ], [ 0, %visit.i.i1.preheader.i ]
  %10 = phi i32 [ %12, %tailrec.then.9.i.i.i ], [ 42, %visit.i.i1.preheader.i ]
  %11 = mul i32 %10, 25173
  %12 = add i32 %11, 13849
  %.lhs.trunc.i.i.i = trunc i32 %12 to i16
  %13 = urem i16 %.lhs.trunc.i.i.i, 100
  %.zext.i.i.i = zext nneg i16 %13 to i32
  %14 = add nsw i32 %.zext.i.i.i, -50
  %slot.i.i.i.i = getelementptr inbounds nuw [4 x i8], ptr %calloc74.i, i64 %indvars.iv.i.i15.i
  store i32 %14, ptr %slot.i.i.i.i, align 4
  %indvars.iv.next.i.i16.i = add nuw nsw i64 %indvars.iv.i.i15.i, 1
  %exitcond.not.i.i17.i = icmp eq i64 %indvars.iv.next.i.i16.i, 250000
  br i1 %exitcond.not.i.i17.i, label %tailrec.then.9.i.i18.i, label %tailrec.then.9.i.i.i

tailrec.then.9.i.i18.i:                           ; preds = %tailrec.then.9.i.i.i, %tailrec.then.9.i.i18.i
  %indvars.iv.i.i19.i = phi i64 [ %indvars.iv.next.i.i23.i, %tailrec.then.9.i.i18.i ], [ 0, %tailrec.then.9.i.i.i ]
  %15 = phi i32 [ %17, %tailrec.then.9.i.i18.i ], [ 1337, %tailrec.then.9.i.i.i ]
  %16 = mul i32 %15, 25173
  %17 = add i32 %16, 13849
  %.lhs.trunc.i.i20.i = trunc i32 %17 to i16
  %18 = urem i16 %.lhs.trunc.i.i20.i, 100
  %.zext.i.i21.i = zext nneg i16 %18 to i32
  %19 = add nsw i32 %.zext.i.i21.i, -50
  %slot.i.i.i22.i = getelementptr inbounds nuw [4 x i8], ptr %calloc73.i, i64 %indvars.iv.i.i19.i
  store i32 %19, ptr %slot.i.i.i22.i, align 4
  %indvars.iv.next.i.i23.i = add nuw nsw i64 %indvars.iv.i.i19.i, 1
  %exitcond.not.i.i24.i = icmp eq i64 %indvars.iv.next.i.i23.i, 250000
  br i1 %exitcond.not.i.i24.i, label %tailrec.then.11.i.i.i, label %tailrec.then.9.i.i18.i

tailrec.then.11.i.i.i:                            ; preds = %tailrec.then.9.i.i18.i, %matmul_mat_mul_j.exit.i.i.i
  %20 = phi i32 [ %47, %matmul_mat_mul_j.exit.i.i.i ], [ 0, %tailrec.then.9.i.i18.i ]
  %21 = mul nuw nsw i32 %20, 500
  br label %tailrec.then.13.i.i.i.i

tailrec.then.13.i.i.i.i:                          ; preds = %matmul_mat_mul_k.exit.i.i.i.i, %tailrec.then.11.i.i.i
  %indvars.iv.i.i.i.i = phi i64 [ 0, %tailrec.then.11.i.i.i ], [ %indvars.iv.next.i.i.i.i, %matmul_mat_mul_k.exit.i.i.i.i ]
  %invariant.gep.i.i.i.i.i = getelementptr [4 x i8], ptr %calloc73.i, i64 %indvars.iv.i.i.i.i
  br label %vector.body

vector.body:                                      ; preds = %vector.body, %tailrec.then.13.i.i.i.i
  %index = phi i64 [ 0, %tailrec.then.13.i.i.i.i ], [ %index.next, %vector.body ]
  %vec.phi = phi i32 [ 0, %tailrec.then.13.i.i.i.i ], [ %41, %vector.body ]
  %vec.phi66 = phi i32 [ 0, %tailrec.then.13.i.i.i.i ], [ %42, %vector.body ]
  %22 = trunc i64 %index to i32
  %23 = or disjoint i32 %22, 1
  %24 = add nuw nsw i32 %21, %22
  %25 = add nuw nsw i32 %21, %23
  %26 = sext i32 %24 to i64
  %27 = sext i32 %25 to i64
  %28 = getelementptr inbounds [4 x i8], ptr %calloc74.i, i64 %26
  %29 = getelementptr inbounds [4 x i8], ptr %calloc74.i, i64 %27
  %30 = load i32, ptr %28, align 4
  %31 = load i32, ptr %29, align 4
  %32 = mul nuw nsw i64 %index, 2000
  %33 = mul nuw i64 %index, 2000
  %34 = getelementptr i8, ptr %invariant.gep.i.i.i.i.i, i64 %32
  %35 = getelementptr i8, ptr %invariant.gep.i.i.i.i.i, i64 %33
  %36 = getelementptr i8, ptr %35, i64 2000
  %37 = load i32, ptr %34, align 4
  %38 = load i32, ptr %36, align 4
  %39 = mul i32 %37, %30
  %40 = mul i32 %38, %31
  %41 = add i32 %39, %vec.phi
  %42 = add i32 %40, %vec.phi66
  %index.next = add nuw i64 %index, 2
  %43 = icmp eq i64 %index.next, 500
  br i1 %43, label %matmul_mat_mul_k.exit.i.i.i.i, label %vector.body, !llvm.loop !10

matmul_mat_mul_k.exit.i.i.i.i:                    ; preds = %vector.body
  %bin.rdx = add i32 %42, %41
  %44 = trunc nuw nsw i64 %indvars.iv.i.i.i.i to i32
  %45 = add nuw nsw i32 %21, %44
  %46 = sext i32 %45 to i64
  %slot.i.i.i.i.i = getelementptr inbounds [4 x i8], ptr %calloc.i, i64 %46
  store i32 %bin.rdx, ptr %slot.i.i.i.i.i, align 4
  %indvars.iv.next.i.i.i.i = add nuw nsw i64 %indvars.iv.i.i.i.i, 1
  %exitcond.not.i.i.i.i = icmp eq i64 %indvars.iv.next.i.i.i.i, 500
  br i1 %exitcond.not.i.i.i.i, label %matmul_mat_mul_j.exit.i.i.i, label %tailrec.then.13.i.i.i.i

matmul_mat_mul_j.exit.i.i.i:                      ; preds = %matmul_mat_mul_k.exit.i.i.i.i
  %47 = add nuw nsw i32 %20, 1
  %exitcond.not.i.i26.i = icmp eq i32 %47, 500
  br i1 %exitcond.not.i.i26.i, label %vector.body68, label %tailrec.then.11.i.i.i

vector.body68:                                    ; preds = %matmul_mat_mul_j.exit.i.i.i, %vector.body68
  %index69 = phi i64 [ %index.next74, %vector.body68 ], [ 0, %matmul_mat_mul_j.exit.i.i.i ]
  %vec.phi70 = phi i32 [ %63, %vector.body68 ], [ 0, %matmul_mat_mul_j.exit.i.i.i ]
  %vec.phi71 = phi i32 [ %64, %vector.body68 ], [ 0, %matmul_mat_mul_j.exit.i.i.i ]
  %vec.phi72 = phi i32 [ %65, %vector.body68 ], [ 0, %matmul_mat_mul_j.exit.i.i.i ]
  %vec.phi73 = phi i32 [ %66, %vector.body68 ], [ 0, %matmul_mat_mul_j.exit.i.i.i ]
  %48 = mul nuw nsw i64 %index69, 2004
  %49 = mul nuw i64 %index69, 2004
  %50 = mul nuw i64 %index69, 2004
  %51 = mul nuw i64 %index69, 2004
  %52 = getelementptr inbounds nuw i8, ptr %calloc.i, i64 %48
  %53 = getelementptr inbounds nuw i8, ptr %calloc.i, i64 %49
  %54 = getelementptr inbounds nuw i8, ptr %53, i64 2004
  %55 = getelementptr inbounds nuw i8, ptr %calloc.i, i64 %50
  %56 = getelementptr inbounds nuw i8, ptr %55, i64 4008
  %57 = getelementptr inbounds nuw i8, ptr %calloc.i, i64 %51
  %58 = getelementptr inbounds nuw i8, ptr %57, i64 6012
  %59 = load i32, ptr %52, align 4
  %60 = load i32, ptr %54, align 4
  %61 = load i32, ptr %56, align 4
  %62 = load i32, ptr %58, align 4
  %63 = add i32 %59, %vec.phi70
  %64 = add i32 %60, %vec.phi71
  %65 = add i32 %61, %vec.phi72
  %66 = add i32 %62, %vec.phi73
  %index.next74 = add nuw i64 %index69, 4
  %67 = icmp eq i64 %index.next74, 500
  br i1 %67, label %middle.block75, label %vector.body68, !llvm.loop !13

middle.block75:                                   ; preds = %vector.body68
  %bin.rdx76 = add i32 %64, %63
  %bin.rdx77 = add i32 %65, %bin.rdx76
  %bin.rdx78 = add i32 %66, %bin.rdx77
  call void @llvm.lifetime.start.p0(ptr nonnull %3) #10
  call void @llvm.lifetime.start.p0(ptr nonnull %2) #10
  %68 = icmp slt i32 %bin.rdx78, 0
  br i1 %68, label %69, label %72

69:                                               ; preds = %middle.block75
  %70 = getelementptr inbounds nuw i8, ptr %3, i64 1
  store i8 45, ptr %3, align 1, !tbaa !14
  %71 = sub i32 0, %bin.rdx78
  br label %72

72:                                               ; preds = %69, %middle.block75
  %73 = phi ptr [ %70, %69 ], [ %3, %middle.block75 ]
  %74 = phi i64 [ 1, %69 ], [ 0, %middle.block75 ]
  %75 = phi i32 [ %71, %69 ], [ %bin.rdx78, %middle.block75 ]
  br label %76

76:                                               ; preds = %76, %72
  %77 = phi i32 [ %75, %72 ], [ %79, %76 ]
  %78 = phi i64 [ 0, %72 ], [ %84, %76 ]
  %79 = udiv i32 %77, 10
  %80 = mul i32 %79, 246
  %81 = add i32 %80, %77
  %82 = trunc i32 %81 to i8
  %83 = add i8 %82, 48
  %84 = add i64 %78, 1
  %85 = getelementptr inbounds nuw i8, ptr %2, i64 %78
  store i8 %83, ptr %85, align 1, !tbaa !14
  %86 = icmp ult i32 %77, 10
  br i1 %86, label %87, label %76, !llvm.loop !15

87:                                               ; preds = %76
  %88 = add i64 %84, %74
  %89 = icmp ugt i64 %88, 11
  br i1 %89, label %.loopexit.i.i.i, label %90

90:                                               ; preds = %87
  %91 = icmp eq i64 %84, 0
  br i1 %91, label %.loopexit.i.i.i, label %92

92:                                               ; preds = %90
  %93 = icmp ult i64 %84, 8
  br i1 %93, label %.preheader, label %94

94:                                               ; preds = %92
  %95 = icmp ult i64 %84, 64
  br i1 %95, label %127, label %96

96:                                               ; preds = %94
  %97 = and i64 %84, -64
  br label %98

98:                                               ; preds = %98, %96
  %99 = phi i64 [ 0, %96 ], [ %118, %98 ]
  %100 = sub i64 %78, %99
  %101 = getelementptr inbounds nuw i8, ptr %2, i64 %100
  %102 = getelementptr inbounds i8, ptr %101, i64 -15
  %103 = getelementptr inbounds i8, ptr %101, i64 -31
  %104 = getelementptr inbounds i8, ptr %101, i64 -47
  %105 = getelementptr inbounds i8, ptr %101, i64 -63
  %106 = load <16 x i8>, ptr %102, align 1, !tbaa !14
  %107 = load <16 x i8>, ptr %103, align 1, !tbaa !14
  %108 = load <16 x i8>, ptr %104, align 1, !tbaa !14
  %109 = load <16 x i8>, ptr %105, align 1, !tbaa !14
  %110 = shufflevector <16 x i8> %106, <16 x i8> poison, <16 x i32> <i32 15, i32 14, i32 13, i32 12, i32 11, i32 10, i32 9, i32 8, i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %111 = shufflevector <16 x i8> %107, <16 x i8> poison, <16 x i32> <i32 15, i32 14, i32 13, i32 12, i32 11, i32 10, i32 9, i32 8, i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %112 = shufflevector <16 x i8> %108, <16 x i8> poison, <16 x i32> <i32 15, i32 14, i32 13, i32 12, i32 11, i32 10, i32 9, i32 8, i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %113 = shufflevector <16 x i8> %109, <16 x i8> poison, <16 x i32> <i32 15, i32 14, i32 13, i32 12, i32 11, i32 10, i32 9, i32 8, i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %114 = getelementptr inbounds nuw i8, ptr %73, i64 %99
  %115 = getelementptr inbounds nuw i8, ptr %114, i64 16
  %116 = getelementptr inbounds nuw i8, ptr %114, i64 32
  %117 = getelementptr inbounds nuw i8, ptr %114, i64 48
  store <16 x i8> %110, ptr %114, align 1, !tbaa !14
  store <16 x i8> %111, ptr %115, align 1, !tbaa !14
  store <16 x i8> %112, ptr %116, align 1, !tbaa !14
  store <16 x i8> %113, ptr %117, align 1, !tbaa !14
  %118 = add nuw i64 %99, 64
  %119 = icmp eq i64 %118, %97
  br i1 %119, label %120, label %98, !llvm.loop !17

120:                                              ; preds = %98
  %121 = or disjoint i64 %97, %74
  %122 = icmp eq i64 %84, %97
  br i1 %122, label %.loopexit.i.i.i, label %123

123:                                              ; preds = %120
  %124 = and i64 %84, 63
  %125 = and i64 %84, 56
  %126 = icmp eq i64 %125, 0
  br i1 %126, label %.preheader, label %127, !prof !18

127:                                              ; preds = %123, %94
  %128 = phi i64 [ %97, %123 ], [ 0, %94 ]
  %129 = and i64 %84, -8
  br label %130

130:                                              ; preds = %130, %127
  %131 = phi i64 [ %128, %127 ], [ %138, %130 ]
  %132 = sub i64 %78, %131
  %133 = getelementptr inbounds nuw i8, ptr %2, i64 %132
  %134 = getelementptr inbounds i8, ptr %133, i64 -7
  %135 = load <8 x i8>, ptr %134, align 1, !tbaa !14
  %136 = shufflevector <8 x i8> %135, <8 x i8> poison, <8 x i32> <i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %137 = getelementptr inbounds nuw i8, ptr %73, i64 %131
  store <8 x i8> %136, ptr %137, align 1, !tbaa !14
  %138 = add nuw i64 %131, 8
  %139 = icmp eq i64 %138, %129
  br i1 %139, label %140, label %130, !llvm.loop !19

140:                                              ; preds = %130
  %141 = and i64 %84, 7
  %142 = or disjoint i64 %129, %74
  %143 = icmp eq i64 %84, %129
  br i1 %143, label %.loopexit.i.i.i, label %.preheader

.preheader:                                       ; preds = %140, %123, %92
  %.ph = phi i64 [ %141, %140 ], [ %124, %123 ], [ %84, %92 ]
  %.ph85 = phi i64 [ %142, %140 ], [ %121, %123 ], [ %74, %92 ]
  br label %144

144:                                              ; preds = %.preheader, %144
  %145 = phi i64 [ %147, %144 ], [ %.ph, %.preheader ]
  %146 = phi i64 [ %150, %144 ], [ %.ph85, %.preheader ]
  %147 = add i64 %145, -1
  %148 = getelementptr inbounds nuw i8, ptr %2, i64 %147
  %149 = load i8, ptr %148, align 1, !tbaa !14
  %150 = add i64 %146, 1
  %151 = getelementptr inbounds nuw i8, ptr %3, i64 %146
  store i8 %149, ptr %151, align 1, !tbaa !14
  %152 = icmp eq i64 %147, 0
  br i1 %152, label %.loopexit.i.i.i, label %144, !llvm.loop !20

.loopexit.i.i.i:                                  ; preds = %144, %140, %120, %90, %87
  %153 = phi i64 [ 0, %87 ], [ %74, %90 ], [ %142, %140 ], [ %121, %120 ], [ %150, %144 ]
  call void @llvm.lifetime.end.p0(ptr nonnull %2) #10
  %154 = add i64 %153, 1
  %155 = tail call ptr @malloc(i64 noundef %154) #11
  %156 = icmp eq ptr %155, null
  br i1 %156, label %157, label %158

157:                                              ; preds = %.loopexit.i.i.i
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

158:                                              ; preds = %.loopexit.i.i.i
  call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %155, ptr noundef nonnull align 1 %3, i64 noundef %153, i1 noundef false) #10
  %159 = getelementptr inbounds nuw i8, ptr %155, i64 %153
  store i8 0, ptr %159, align 1, !tbaa !14
  call void @llvm.lifetime.end.p0(ptr nonnull %3) #10
  %sext.i = shl i64 %153, 32
  %160 = ashr exact i64 %sext.i, 32
  %161 = add nsw i64 %160, 16
  %162 = icmp ugt i64 %161, 2147483647
  br i1 %162, label %163, label %164

163:                                              ; preds = %158
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.32)
  unreachable

164:                                              ; preds = %158
  %165 = add nsw i64 %160, 17
  %166 = tail call ptr @malloc(i64 noundef %165) #11
  %167 = icmp eq ptr %166, null
  br i1 %167, label %168, label %matmul__anon_145.exit.i

168:                                              ; preds = %164
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

matmul__anon_145.exit.i:                          ; preds = %164
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 dereferenceable(16) %166, ptr noundef nonnull align 1 dereferenceable(16) @str.0, i64 noundef 16, i1 noundef false) #10
  %169 = getelementptr inbounds nuw i8, ptr %166, i64 16
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %169, ptr noundef nonnull align 1 %155, i64 noundef %160, i1 noundef false) #10
  %170 = getelementptr inbounds nuw i8, ptr %166, i64 %161
  store i8 0, ptr %170, align 1, !tbaa !14
  tail call void @free(ptr noundef nonnull %155)
  %171 = load ptr, ptr @stdout_buffer, align 8, !tbaa !21
  %172 = icmp eq ptr %171, null
  br i1 %172, label %173, label %184

173:                                              ; preds = %matmul__anon_145.exit.i
  %174 = tail call dereferenceable_or_null(32) ptr @malloc(i64 noundef 32) #11
  %175 = icmp eq ptr %174, null
  br i1 %175, label %176, label %177

176:                                              ; preds = %173
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

177:                                              ; preds = %173
  store <2 x i64> <i64 8192, i64 0>, ptr %174, align 8, !tbaa !23
  %178 = getelementptr inbounds nuw i8, ptr %174, i64 24
  store i32 1, ptr %178, align 8, !tbaa !25
  %179 = tail call dereferenceable_or_null(8192) ptr @malloc(i64 noundef 8192) #11
  %180 = getelementptr inbounds nuw i8, ptr %174, i64 16
  store ptr %179, ptr %180, align 8, !tbaa !28
  %181 = icmp eq ptr %179, null
  br i1 %181, label %182, label %183

182:                                              ; preds = %177
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

183:                                              ; preds = %177
  store ptr %174, ptr @stdout_buffer, align 8, !tbaa !21
  br label %184

184:                                              ; preds = %183, %matmul__anon_145.exit.i
  %185 = phi ptr [ %174, %183 ], [ %171, %matmul__anon_145.exit.i ]
  %.not.i = icmp eq i64 %161, 0
  %186 = getelementptr inbounds nuw i8, ptr %185, i64 8
  br i1 %.not.i, label %187, label %189

187:                                              ; preds = %184
  %188 = load i64, ptr %186, align 8, !tbaa !29
  br label %.loopexit10.i.i.i

189:                                              ; preds = %184
  %190 = getelementptr inbounds nuw i8, ptr %185, i64 16
  %191 = getelementptr inbounds nuw i8, ptr %185, i64 24
  %192 = load i64, ptr %186, align 8, !tbaa !29
  br label %193

193:                                              ; preds = %209, %189
  %194 = phi i64 [ %217, %209 ], [ %192, %189 ]
  %195 = phi i64 [ %219, %209 ], [ %161, %189 ]
  %196 = phi ptr [ %218, %209 ], [ %166, %189 ]
  %197 = load i64, ptr %185, align 8, !tbaa !30
  %198 = icmp eq i64 %194, %197
  %199 = load ptr, ptr %190, align 8, !tbaa !28
  br i1 %198, label %200, label %209

200:                                              ; preds = %193
  %201 = icmp eq ptr %199, null
  %202 = icmp eq i64 %194, 0
  %203 = or i1 %202, %201
  br i1 %203, label %209, label %204

204:                                              ; preds = %200
  %205 = load i32, ptr %191, align 8, !tbaa !25
  %206 = tail call i64 @"\01_write"(i32 noundef %205, ptr noundef nonnull %199, i64 noundef %194) #10
  store i64 0, ptr %186, align 8, !tbaa !29
  %207 = load i64, ptr %185, align 8, !tbaa !30
  %208 = load ptr, ptr %190, align 8, !tbaa !28
  br label %209

209:                                              ; preds = %204, %200, %193
  %210 = phi ptr [ %208, %204 ], [ %199, %200 ], [ %199, %193 ]
  %211 = phi i64 [ 0, %204 ], [ %194, %200 ], [ %194, %193 ]
  %212 = phi i64 [ %207, %204 ], [ %194, %200 ], [ %197, %193 ]
  %213 = sub i64 %212, %211
  %214 = tail call i64 @llvm.umin.i64(i64 %195, i64 %213)
  %215 = getelementptr inbounds nuw i8, ptr %210, i64 %211
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef align 1 %215, ptr noundef align 1 %196, i64 noundef %214, i1 noundef false) #10
  %216 = load i64, ptr %186, align 8, !tbaa !29
  %217 = add i64 %216, %214
  store i64 %217, ptr %186, align 8, !tbaa !29
  %218 = getelementptr inbounds nuw i8, ptr %196, i64 %214
  %219 = sub i64 %195, %214
  %220 = icmp eq i64 %219, 0
  br i1 %220, label %.loopexit10.i.i.i, label %193

.loopexit10.i.i.i:                                ; preds = %209, %187
  %221 = phi i64 [ %188, %187 ], [ %217, %209 ]
  %222 = getelementptr inbounds nuw i8, ptr %185, i64 16
  %223 = getelementptr inbounds nuw i8, ptr %185, i64 24
  br label %224

224:                                              ; preds = %245, %.loopexit10.i.i.i
  %225 = phi i64 [ %221, %.loopexit10.i.i.i ], [ %251, %245 ]
  %226 = phi ptr [ @.str.1, %.loopexit10.i.i.i ], [ %252, %245 ]
  %227 = load i64, ptr %185, align 8, !tbaa !30
  %228 = icmp eq i64 %225, %227
  %229 = load ptr, ptr %222, align 8, !tbaa !28
  br i1 %228, label %234, label %.thread.i.i.i

.thread.i.i.i:                                    ; preds = %224
  %230 = getelementptr inbounds nuw i8, ptr %229, i64 %225
  %231 = load i8, ptr %226, align 1
  store i8 %231, ptr %230, align 1
  %232 = load i64, ptr %186, align 8, !tbaa !29
  %233 = add i64 %232, 1
  store i64 %233, ptr %186, align 8, !tbaa !29
  br label %matmul_main.exit

234:                                              ; preds = %224
  %235 = icmp eq ptr %229, null
  %236 = icmp eq i64 %225, 0
  %237 = or i1 %236, %235
  br i1 %237, label %245, label %238

238:                                              ; preds = %234
  %239 = load i32, ptr %223, align 8, !tbaa !25
  %240 = tail call i64 @"\01_write"(i32 noundef %239, ptr noundef nonnull %229, i64 noundef %225) #10
  store i64 0, ptr %186, align 8, !tbaa !29
  %241 = load i64, ptr %185, align 8, !tbaa !30
  %242 = load ptr, ptr %222, align 8, !tbaa !28
  %243 = icmp ne i64 %241, 0
  %244 = zext i1 %243 to i64
  br label %245

245:                                              ; preds = %238, %234
  %246 = phi ptr [ %242, %238 ], [ %229, %234 ]
  %247 = phi i64 [ 0, %238 ], [ %225, %234 ]
  %248 = phi i64 [ %244, %238 ], [ 0, %234 ]
  %249 = getelementptr inbounds nuw i8, ptr %246, i64 %247
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef align 1 %249, ptr noundef align 1 %226, i64 noundef %248, i1 noundef false) #10
  %250 = load i64, ptr %186, align 8, !tbaa !29
  %251 = add i64 %250, %248
  store i64 %251, ptr %186, align 8, !tbaa !29
  %252 = getelementptr inbounds nuw i8, ptr %226, i64 %248
  %253 = icmp eq i64 %248, 0
  br i1 %253, label %224, label %matmul_main.exit

matmul_main.exit:                                 ; preds = %245, %.thread.i.i.i
  tail call void @free(ptr noundef nonnull %166)
  tail call void @free(ptr noundef nonnull %calloc.i)
  tail call void @free(ptr noundef nonnull %calloc73.i)
  tail call void @free(ptr noundef nonnull %calloc74.i)
  %254 = load ptr, ptr @stdout_buffer, align 8, !tbaa !21
  %255 = icmp eq ptr %254, null
  br i1 %255, label %256, label %267

256:                                              ; preds = %matmul_main.exit
  %257 = tail call dereferenceable_or_null(32) ptr @malloc(i64 noundef 32) #11
  %258 = icmp eq ptr %257, null
  br i1 %258, label %259, label %260

259:                                              ; preds = %256
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

260:                                              ; preds = %256
  store <2 x i64> <i64 8192, i64 0>, ptr %257, align 8, !tbaa !23
  %261 = getelementptr inbounds nuw i8, ptr %257, i64 24
  store i32 1, ptr %261, align 8, !tbaa !25
  %262 = tail call dereferenceable_or_null(8192) ptr @malloc(i64 noundef 8192) #11
  %263 = getelementptr inbounds nuw i8, ptr %257, i64 16
  store ptr %262, ptr %263, align 8, !tbaa !28
  %264 = icmp eq ptr %262, null
  br i1 %264, label %265, label %266

265:                                              ; preds = %260
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

266:                                              ; preds = %260
  store ptr %257, ptr @stdout_buffer, align 8, !tbaa !21
  br label %271

267:                                              ; preds = %matmul_main.exit
  %268 = getelementptr inbounds nuw i8, ptr %254, i64 16
  %269 = load ptr, ptr %268, align 8, !tbaa !28
  %270 = icmp eq ptr %269, null
  br i1 %270, label %mml_sys_flush.exit, label %271

271:                                              ; preds = %267, %266
  %272 = phi ptr [ %257, %266 ], [ %254, %267 ]
  %273 = phi ptr [ %262, %266 ], [ %269, %267 ]
  %274 = getelementptr inbounds nuw i8, ptr %272, i64 8
  %275 = load i64, ptr %274, align 8, !tbaa !29
  %276 = icmp eq i64 %275, 0
  br i1 %276, label %mml_sys_flush.exit, label %277

277:                                              ; preds = %271
  %278 = getelementptr inbounds nuw i8, ptr %272, i64 24
  %279 = load i32, ptr %278, align 8, !tbaa !25
  %280 = tail call i64 @"\01_write"(i32 noundef %279, ptr noundef nonnull %273, i64 noundef %275) #10
  store i64 0, ptr %274, align 8, !tbaa !29
  br label %mml_sys_flush.exit

mml_sys_flush.exit:                               ; preds = %267, %271, %277
  ret i32 0
}

; Function Attrs: mustprogress nofree nounwind willreturn allockind("alloc,uninitialized") allocsize(0) memory(inaccessiblemem: readwrite, errnomem: write)
declare noalias noundef ptr @malloc(i64 noundef) local_unnamed_addr #1

; Function Attrs: cold noreturn nounwind ssp uwtable(sync)
define internal fastcc void @mml_panic(ptr noundef %0) unnamed_addr #2 {
  %2 = tail call i64 @"\01_write"(i32 noundef 2, ptr noundef nonnull @.str.30, i64 noundef 7) #10
  %3 = tail call i64 @strlen(ptr noundef nonnull dereferenceable(1) %0) #10
  %4 = tail call i64 @"\01_write"(i32 noundef 2, ptr noundef nonnull %0, i64 noundef %3) #10
  %5 = tail call i64 @"\01_write"(i32 noundef 2, ptr noundef nonnull @.str.1, i64 noundef 1) #10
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

; Function Attrs: nofree nounwind willreturn allockind("alloc,zeroed") allocsize(0,1) memory(inaccessiblemem: readwrite, errnomem: write)
declare noalias noundef ptr @calloc(i64 noundef, i64 noundef) local_unnamed_addr #9

attributes #0 = { nounwind "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #1 = { mustprogress nofree nounwind willreturn allockind("alloc,uninitialized") allocsize(0) memory(inaccessiblemem: readwrite, errnomem: write) "alloc-family"="malloc" "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #2 = { cold noreturn nounwind ssp uwtable(sync) "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #3 = { "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #4 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: read) "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #5 = { cold nofree noreturn nounwind "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #6 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #7 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #8 = { mustprogress nounwind willreturn allockind("free") memory(argmem: readwrite, inaccessiblemem: readwrite) "alloc-family"="malloc" "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #9 = { nofree nounwind willreturn allockind("alloc,zeroed") allocsize(0,1) memory(inaccessiblemem: readwrite, errnomem: write) "alloc-family"="malloc" }
attributes #10 = { nounwind }
attributes #11 = { allocsize(0) }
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
