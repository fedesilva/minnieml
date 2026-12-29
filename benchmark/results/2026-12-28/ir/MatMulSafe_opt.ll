; ModuleID = 'MatMulSafe_opt.bc'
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
  %calloc73.i = tail call dereferenceable_or_null(1000000) ptr @calloc(i64 1, i64 1000000)
  %4 = icmp eq ptr %calloc73.i, null
  br i1 %4, label %6, label %visit.i.i.preheader.i

visit.i.i.preheader.i:                            ; preds = %entry
  %calloc72.i = tail call dereferenceable_or_null(1000000) ptr @calloc(i64 1, i64 1000000)
  %5 = icmp eq ptr %calloc72.i, null
  br i1 %5, label %8, label %visit.i.i1.preheader.i

6:                                                ; preds = %entry
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

visit.i.i1.preheader.i:                           ; preds = %visit.i.i.preheader.i
  %calloc.i = tail call dereferenceable_or_null(1000000) ptr @calloc(i64 1, i64 1000000)
  %7 = icmp eq ptr %calloc.i, null
  br i1 %7, label %9, label %matmulsafe_array_set__instance_15.exit.i.i.i

8:                                                ; preds = %visit.i.i.preheader.i
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

9:                                                ; preds = %visit.i.i1.preheader.i
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

matmulsafe_array_set__instance_15.exit.i.i.i:     ; preds = %visit.i.i1.preheader.i, %matmulsafe_array_set__instance_15.exit.i.i.i
  %indvars.iv.i.i15.i = phi i64 [ %indvars.iv.next.i.i16.i, %matmulsafe_array_set__instance_15.exit.i.i.i ], [ 0, %visit.i.i1.preheader.i ]
  %10 = phi i32 [ %12, %matmulsafe_array_set__instance_15.exit.i.i.i ], [ 42, %visit.i.i1.preheader.i ]
  %11 = mul i32 %10, 25173
  %12 = add i32 %11, 13849
  %.lhs.trunc.i.i = trunc i32 %12 to i16
  %13 = urem i16 %.lhs.trunc.i.i, 100
  %.zext.i.i = zext nneg i16 %13 to i32
  %14 = add nsw i32 %.zext.i.i, -50
  %slot.i.i.i.i = getelementptr inbounds nuw [4 x i8], ptr %calloc73.i, i64 %indvars.iv.i.i15.i
  store i32 %14, ptr %slot.i.i.i.i, align 4
  %indvars.iv.next.i.i16.i = add nuw nsw i64 %indvars.iv.i.i15.i, 1
  %exitcond.not.i.i17.i = icmp eq i64 %indvars.iv.next.i.i16.i, 250000
  br i1 %exitcond.not.i.i17.i, label %matmulsafe_array_set__instance_15.exit.i.i18.i, label %matmulsafe_array_set__instance_15.exit.i.i.i

matmulsafe_array_set__instance_15.exit.i.i18.i:   ; preds = %matmulsafe_array_set__instance_15.exit.i.i.i, %matmulsafe_array_set__instance_15.exit.i.i18.i
  %indvars.iv.i.i19.i = phi i64 [ %indvars.iv.next.i.i23.i, %matmulsafe_array_set__instance_15.exit.i.i18.i ], [ 0, %matmulsafe_array_set__instance_15.exit.i.i.i ]
  %15 = phi i32 [ %17, %matmulsafe_array_set__instance_15.exit.i.i18.i ], [ 1337, %matmulsafe_array_set__instance_15.exit.i.i.i ]
  %16 = mul i32 %15, 25173
  %17 = add i32 %16, 13849
  %.lhs.trunc.i20.i = trunc i32 %17 to i16
  %18 = urem i16 %.lhs.trunc.i20.i, 100
  %.zext.i21.i = zext nneg i16 %18 to i32
  %19 = add nsw i32 %.zext.i21.i, -50
  %slot.i.i.i22.i = getelementptr inbounds nuw [4 x i8], ptr %calloc72.i, i64 %indvars.iv.i.i19.i
  store i32 %19, ptr %slot.i.i.i22.i, align 4
  %indvars.iv.next.i.i23.i = add nuw nsw i64 %indvars.iv.i.i19.i, 1
  %exitcond.not.i.i24.i = icmp eq i64 %indvars.iv.next.i.i23.i, 250000
  br i1 %exitcond.not.i.i24.i, label %tailrec.then.22.i.i.i, label %matmulsafe_array_set__instance_15.exit.i.i18.i

tailrec.then.22.i.i.i:                            ; preds = %matmulsafe_array_set__instance_15.exit.i.i18.i, %matmulsafe_mat_mul_j_68.exit.loopexit.i.i.i
  %20 = phi i32 [ %47, %matmulsafe_mat_mul_j_68.exit.loopexit.i.i.i ], [ 0, %matmulsafe_array_set__instance_15.exit.i.i18.i ]
  %21 = mul nuw nsw i32 %20, 500
  br label %tailrec.then.24.us.i.i.i.i

tailrec.then.24.us.i.i.i.i:                       ; preds = %matmulsafe_array_set__instance_15.exit.us.i.i.i.i, %tailrec.then.22.i.i.i
  %indvars.iv42.i.i.i.i = phi i64 [ 0, %tailrec.then.22.i.i.i ], [ %indvars.iv.next43.i.i.i.i, %matmulsafe_array_set__instance_15.exit.us.i.i.i.i ]
  %invariant.gep.i = getelementptr inbounds nuw [4 x i8], ptr %calloc72.i, i64 %indvars.iv42.i.i.i.i
  br label %vector.body

vector.body:                                      ; preds = %vector.body, %tailrec.then.24.us.i.i.i.i
  %index = phi i64 [ 0, %tailrec.then.24.us.i.i.i.i ], [ %index.next, %vector.body ]
  %vec.phi = phi i32 [ 0, %tailrec.then.24.us.i.i.i.i ], [ %41, %vector.body ]
  %vec.phi66 = phi i32 [ 0, %tailrec.then.24.us.i.i.i.i ], [ %42, %vector.body ]
  %22 = trunc i64 %index to i32
  %23 = or disjoint i32 %22, 1
  %24 = add nuw nsw i32 %21, %22
  %25 = add nuw nsw i32 %21, %23
  %26 = zext nneg i32 %24 to i64
  %27 = zext nneg i32 %25 to i64
  %28 = getelementptr inbounds nuw [4 x i8], ptr %calloc73.i, i64 %26
  %29 = getelementptr inbounds nuw [4 x i8], ptr %calloc73.i, i64 %27
  %30 = load i32, ptr %28, align 4
  %31 = load i32, ptr %29, align 4
  %32 = mul nuw nsw i64 %index, 2000
  %33 = mul nuw i64 %index, 2000
  %34 = getelementptr inbounds nuw i8, ptr %invariant.gep.i, i64 %32
  %35 = getelementptr inbounds nuw i8, ptr %invariant.gep.i, i64 %33
  %36 = getelementptr inbounds nuw i8, ptr %35, i64 2000
  %37 = load i32, ptr %34, align 4
  %38 = load i32, ptr %36, align 4
  %39 = mul i32 %37, %30
  %40 = mul i32 %38, %31
  %41 = add i32 %39, %vec.phi
  %42 = add i32 %40, %vec.phi66
  %index.next = add nuw i64 %index, 2
  %43 = icmp eq i64 %index.next, 500
  br i1 %43, label %matmulsafe_array_set__instance_15.exit.us.i.i.i.i, label %vector.body, !llvm.loop !10

matmulsafe_array_set__instance_15.exit.us.i.i.i.i: ; preds = %vector.body
  %bin.rdx = add i32 %42, %41
  %44 = trunc nsw i64 %indvars.iv42.i.i.i.i to i32
  %45 = add nuw nsw i32 %21, %44
  %46 = zext nneg i32 %45 to i64
  %slot.i.us.i.i.i.i = getelementptr inbounds nuw [4 x i8], ptr %calloc.i, i64 %46
  store i32 %bin.rdx, ptr %slot.i.us.i.i.i.i, align 4
  %indvars.iv.next43.i.i.i.i = add nuw nsw i64 %indvars.iv42.i.i.i.i, 1
  %exitcond46.not.i.i.i.i = icmp eq i64 %indvars.iv.next43.i.i.i.i, 500
  br i1 %exitcond46.not.i.i.i.i, label %matmulsafe_mat_mul_j_68.exit.loopexit.i.i.i, label %tailrec.then.24.us.i.i.i.i

matmulsafe_mat_mul_j_68.exit.loopexit.i.i.i:      ; preds = %matmulsafe_array_set__instance_15.exit.us.i.i.i.i
  %47 = add nuw nsw i32 %20, 1
  %exitcond.not.i.i26.i = icmp eq i32 %47, 500
  br i1 %exitcond.not.i.i26.i, label %vector.body69, label %tailrec.then.22.i.i.i

vector.body69:                                    ; preds = %matmulsafe_mat_mul_j_68.exit.loopexit.i.i.i, %vector.body69
  %index70 = phi i64 [ %index.next75, %vector.body69 ], [ 0, %matmulsafe_mat_mul_j_68.exit.loopexit.i.i.i ]
  %vec.phi71 = phi i32 [ %67, %vector.body69 ], [ 0, %matmulsafe_mat_mul_j_68.exit.loopexit.i.i.i ]
  %vec.phi72 = phi i32 [ %68, %vector.body69 ], [ 0, %matmulsafe_mat_mul_j_68.exit.loopexit.i.i.i ]
  %vec.phi73 = phi i32 [ %69, %vector.body69 ], [ 0, %matmulsafe_mat_mul_j_68.exit.loopexit.i.i.i ]
  %vec.phi74 = phi i32 [ %70, %vector.body69 ], [ 0, %matmulsafe_mat_mul_j_68.exit.loopexit.i.i.i ]
  %48 = mul i64 %index70, 501
  %49 = mul i64 %index70, 501
  %50 = add i64 %49, 501
  %51 = mul i64 %index70, 501
  %52 = add i64 %51, 1002
  %53 = mul i64 %index70, 501
  %54 = add i64 %53, 1503
  %55 = and i64 %48, 4294967292
  %56 = and i64 %50, 4294967293
  %57 = and i64 %52, 4294967294
  %58 = and i64 %54, 4294967295
  %59 = getelementptr inbounds nuw [4 x i8], ptr %calloc.i, i64 %55
  %60 = getelementptr inbounds nuw [4 x i8], ptr %calloc.i, i64 %56
  %61 = getelementptr inbounds nuw [4 x i8], ptr %calloc.i, i64 %57
  %62 = getelementptr inbounds nuw [4 x i8], ptr %calloc.i, i64 %58
  %63 = load i32, ptr %59, align 4
  %64 = load i32, ptr %60, align 4
  %65 = load i32, ptr %61, align 4
  %66 = load i32, ptr %62, align 4
  %67 = add i32 %63, %vec.phi71
  %68 = add i32 %64, %vec.phi72
  %69 = add i32 %65, %vec.phi73
  %70 = add i32 %66, %vec.phi74
  %index.next75 = add nuw i64 %index70, 4
  %71 = icmp eq i64 %index.next75, 500
  br i1 %71, label %middle.block76, label %vector.body69, !llvm.loop !13

middle.block76:                                   ; preds = %vector.body69
  %bin.rdx77 = add i32 %68, %67
  %bin.rdx78 = add i32 %69, %bin.rdx77
  %bin.rdx79 = add i32 %70, %bin.rdx78
  call void @llvm.lifetime.start.p0(ptr nonnull %3) #10
  call void @llvm.lifetime.start.p0(ptr nonnull %2) #10
  %72 = icmp slt i32 %bin.rdx79, 0
  br i1 %72, label %73, label %76

73:                                               ; preds = %middle.block76
  %74 = getelementptr inbounds nuw i8, ptr %3, i64 1
  store i8 45, ptr %3, align 1, !tbaa !14
  %75 = sub i32 0, %bin.rdx79
  br label %76

76:                                               ; preds = %73, %middle.block76
  %77 = phi ptr [ %74, %73 ], [ %3, %middle.block76 ]
  %78 = phi i64 [ 1, %73 ], [ 0, %middle.block76 ]
  %79 = phi i32 [ %75, %73 ], [ %bin.rdx79, %middle.block76 ]
  br label %80

80:                                               ; preds = %80, %76
  %81 = phi i32 [ %79, %76 ], [ %83, %80 ]
  %82 = phi i64 [ 0, %76 ], [ %88, %80 ]
  %83 = udiv i32 %81, 10
  %84 = mul i32 %83, 246
  %85 = add i32 %84, %81
  %86 = trunc i32 %85 to i8
  %87 = add i8 %86, 48
  %88 = add i64 %82, 1
  %89 = getelementptr inbounds nuw i8, ptr %2, i64 %82
  store i8 %87, ptr %89, align 1, !tbaa !14
  %90 = icmp ult i32 %81, 10
  br i1 %90, label %91, label %80, !llvm.loop !15

91:                                               ; preds = %80
  %92 = add i64 %88, %78
  %93 = icmp ugt i64 %92, 11
  br i1 %93, label %.loopexit.i.i.i, label %94

94:                                               ; preds = %91
  %95 = icmp eq i64 %88, 0
  br i1 %95, label %.loopexit.i.i.i, label %96

96:                                               ; preds = %94
  %97 = icmp ult i64 %88, 8
  br i1 %97, label %.preheader, label %98

98:                                               ; preds = %96
  %99 = icmp ult i64 %88, 64
  br i1 %99, label %131, label %100

100:                                              ; preds = %98
  %101 = and i64 %88, -64
  br label %102

102:                                              ; preds = %102, %100
  %103 = phi i64 [ 0, %100 ], [ %122, %102 ]
  %104 = sub i64 %82, %103
  %105 = getelementptr inbounds nuw i8, ptr %2, i64 %104
  %106 = getelementptr inbounds i8, ptr %105, i64 -15
  %107 = getelementptr inbounds i8, ptr %105, i64 -31
  %108 = getelementptr inbounds i8, ptr %105, i64 -47
  %109 = getelementptr inbounds i8, ptr %105, i64 -63
  %110 = load <16 x i8>, ptr %106, align 1, !tbaa !14
  %111 = load <16 x i8>, ptr %107, align 1, !tbaa !14
  %112 = load <16 x i8>, ptr %108, align 1, !tbaa !14
  %113 = load <16 x i8>, ptr %109, align 1, !tbaa !14
  %114 = shufflevector <16 x i8> %110, <16 x i8> poison, <16 x i32> <i32 15, i32 14, i32 13, i32 12, i32 11, i32 10, i32 9, i32 8, i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %115 = shufflevector <16 x i8> %111, <16 x i8> poison, <16 x i32> <i32 15, i32 14, i32 13, i32 12, i32 11, i32 10, i32 9, i32 8, i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %116 = shufflevector <16 x i8> %112, <16 x i8> poison, <16 x i32> <i32 15, i32 14, i32 13, i32 12, i32 11, i32 10, i32 9, i32 8, i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %117 = shufflevector <16 x i8> %113, <16 x i8> poison, <16 x i32> <i32 15, i32 14, i32 13, i32 12, i32 11, i32 10, i32 9, i32 8, i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %118 = getelementptr inbounds nuw i8, ptr %77, i64 %103
  %119 = getelementptr inbounds nuw i8, ptr %118, i64 16
  %120 = getelementptr inbounds nuw i8, ptr %118, i64 32
  %121 = getelementptr inbounds nuw i8, ptr %118, i64 48
  store <16 x i8> %114, ptr %118, align 1, !tbaa !14
  store <16 x i8> %115, ptr %119, align 1, !tbaa !14
  store <16 x i8> %116, ptr %120, align 1, !tbaa !14
  store <16 x i8> %117, ptr %121, align 1, !tbaa !14
  %122 = add nuw i64 %103, 64
  %123 = icmp eq i64 %122, %101
  br i1 %123, label %124, label %102, !llvm.loop !17

124:                                              ; preds = %102
  %125 = or disjoint i64 %101, %78
  %126 = icmp eq i64 %88, %101
  br i1 %126, label %.loopexit.i.i.i, label %127

127:                                              ; preds = %124
  %128 = and i64 %88, 63
  %129 = and i64 %88, 56
  %130 = icmp eq i64 %129, 0
  br i1 %130, label %.preheader, label %131, !prof !18

131:                                              ; preds = %127, %98
  %132 = phi i64 [ %101, %127 ], [ 0, %98 ]
  %133 = and i64 %88, -8
  br label %134

134:                                              ; preds = %134, %131
  %135 = phi i64 [ %132, %131 ], [ %142, %134 ]
  %136 = sub i64 %82, %135
  %137 = getelementptr inbounds nuw i8, ptr %2, i64 %136
  %138 = getelementptr inbounds i8, ptr %137, i64 -7
  %139 = load <8 x i8>, ptr %138, align 1, !tbaa !14
  %140 = shufflevector <8 x i8> %139, <8 x i8> poison, <8 x i32> <i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %141 = getelementptr inbounds nuw i8, ptr %77, i64 %135
  store <8 x i8> %140, ptr %141, align 1, !tbaa !14
  %142 = add nuw i64 %135, 8
  %143 = icmp eq i64 %142, %133
  br i1 %143, label %144, label %134, !llvm.loop !19

144:                                              ; preds = %134
  %145 = and i64 %88, 7
  %146 = or disjoint i64 %133, %78
  %147 = icmp eq i64 %88, %133
  br i1 %147, label %.loopexit.i.i.i, label %.preheader

.preheader:                                       ; preds = %144, %127, %96
  %.ph = phi i64 [ %145, %144 ], [ %128, %127 ], [ %88, %96 ]
  %.ph86 = phi i64 [ %146, %144 ], [ %125, %127 ], [ %78, %96 ]
  br label %148

148:                                              ; preds = %.preheader, %148
  %149 = phi i64 [ %151, %148 ], [ %.ph, %.preheader ]
  %150 = phi i64 [ %154, %148 ], [ %.ph86, %.preheader ]
  %151 = add i64 %149, -1
  %152 = getelementptr inbounds nuw i8, ptr %2, i64 %151
  %153 = load i8, ptr %152, align 1, !tbaa !14
  %154 = add i64 %150, 1
  %155 = getelementptr inbounds nuw i8, ptr %3, i64 %150
  store i8 %153, ptr %155, align 1, !tbaa !14
  %156 = icmp eq i64 %151, 0
  br i1 %156, label %.loopexit.i.i.i, label %148, !llvm.loop !20

.loopexit.i.i.i:                                  ; preds = %148, %144, %124, %94, %91
  %157 = phi i64 [ 0, %91 ], [ %78, %94 ], [ %146, %144 ], [ %125, %124 ], [ %154, %148 ]
  call void @llvm.lifetime.end.p0(ptr nonnull %2) #10
  %158 = add i64 %157, 1
  %159 = tail call ptr @malloc(i64 noundef %158) #11
  %160 = icmp eq ptr %159, null
  br i1 %160, label %161, label %162

161:                                              ; preds = %.loopexit.i.i.i
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

162:                                              ; preds = %.loopexit.i.i.i
  call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %159, ptr noundef nonnull align 1 %3, i64 noundef %157, i1 noundef false) #10
  %163 = getelementptr inbounds nuw i8, ptr %159, i64 %157
  store i8 0, ptr %163, align 1, !tbaa !14
  call void @llvm.lifetime.end.p0(ptr nonnull %3) #10
  %sext.i = shl i64 %157, 32
  %164 = ashr exact i64 %sext.i, 32
  %165 = add nsw i64 %164, 16
  %166 = icmp ugt i64 %165, 2147483647
  br i1 %166, label %167, label %168

167:                                              ; preds = %162
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.32)
  unreachable

168:                                              ; preds = %162
  %169 = add nsw i64 %164, 17
  %170 = tail call ptr @malloc(i64 noundef %169) #11
  %171 = icmp eq ptr %170, null
  br i1 %171, label %172, label %matmulsafe__anon_150.exit.i

172:                                              ; preds = %168
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

matmulsafe__anon_150.exit.i:                      ; preds = %168
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 dereferenceable(16) %170, ptr noundef nonnull align 1 dereferenceable(16) @str.0, i64 noundef 16, i1 noundef false) #10
  %173 = getelementptr inbounds nuw i8, ptr %170, i64 16
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %173, ptr noundef nonnull align 1 %159, i64 noundef %164, i1 noundef false) #10
  %174 = getelementptr inbounds nuw i8, ptr %170, i64 %165
  store i8 0, ptr %174, align 1, !tbaa !14
  tail call void @free(ptr noundef nonnull %159)
  %175 = load ptr, ptr @stdout_buffer, align 8, !tbaa !21
  %176 = icmp eq ptr %175, null
  br i1 %176, label %177, label %188

177:                                              ; preds = %matmulsafe__anon_150.exit.i
  %178 = tail call dereferenceable_or_null(32) ptr @malloc(i64 noundef 32) #11
  %179 = icmp eq ptr %178, null
  br i1 %179, label %180, label %181

180:                                              ; preds = %177
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

181:                                              ; preds = %177
  store <2 x i64> <i64 8192, i64 0>, ptr %178, align 8, !tbaa !23
  %182 = getelementptr inbounds nuw i8, ptr %178, i64 24
  store i32 1, ptr %182, align 8, !tbaa !25
  %183 = tail call dereferenceable_or_null(8192) ptr @malloc(i64 noundef 8192) #11
  %184 = getelementptr inbounds nuw i8, ptr %178, i64 16
  store ptr %183, ptr %184, align 8, !tbaa !28
  %185 = icmp eq ptr %183, null
  br i1 %185, label %186, label %187

186:                                              ; preds = %181
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

187:                                              ; preds = %181
  store ptr %178, ptr @stdout_buffer, align 8, !tbaa !21
  br label %188

188:                                              ; preds = %187, %matmulsafe__anon_150.exit.i
  %189 = phi ptr [ %178, %187 ], [ %175, %matmulsafe__anon_150.exit.i ]
  %.not.i = icmp eq i64 %165, 0
  %190 = getelementptr inbounds nuw i8, ptr %189, i64 8
  br i1 %.not.i, label %191, label %193

191:                                              ; preds = %188
  %192 = load i64, ptr %190, align 8, !tbaa !29
  br label %.loopexit10.i.i.i

193:                                              ; preds = %188
  %194 = getelementptr inbounds nuw i8, ptr %189, i64 16
  %195 = getelementptr inbounds nuw i8, ptr %189, i64 24
  %196 = load i64, ptr %190, align 8, !tbaa !29
  br label %197

197:                                              ; preds = %213, %193
  %198 = phi i64 [ %221, %213 ], [ %196, %193 ]
  %199 = phi i64 [ %223, %213 ], [ %165, %193 ]
  %200 = phi ptr [ %222, %213 ], [ %170, %193 ]
  %201 = load i64, ptr %189, align 8, !tbaa !30
  %202 = icmp eq i64 %198, %201
  %203 = load ptr, ptr %194, align 8, !tbaa !28
  br i1 %202, label %204, label %213

204:                                              ; preds = %197
  %205 = icmp eq ptr %203, null
  %206 = icmp eq i64 %198, 0
  %207 = or i1 %206, %205
  br i1 %207, label %213, label %208

208:                                              ; preds = %204
  %209 = load i32, ptr %195, align 8, !tbaa !25
  %210 = tail call i64 @"\01_write"(i32 noundef %209, ptr noundef nonnull %203, i64 noundef %198) #10
  store i64 0, ptr %190, align 8, !tbaa !29
  %211 = load i64, ptr %189, align 8, !tbaa !30
  %212 = load ptr, ptr %194, align 8, !tbaa !28
  br label %213

213:                                              ; preds = %208, %204, %197
  %214 = phi ptr [ %212, %208 ], [ %203, %204 ], [ %203, %197 ]
  %215 = phi i64 [ 0, %208 ], [ %198, %204 ], [ %198, %197 ]
  %216 = phi i64 [ %211, %208 ], [ %198, %204 ], [ %201, %197 ]
  %217 = sub i64 %216, %215
  %218 = tail call i64 @llvm.umin.i64(i64 %199, i64 %217)
  %219 = getelementptr inbounds nuw i8, ptr %214, i64 %215
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef align 1 %219, ptr noundef align 1 %200, i64 noundef %218, i1 noundef false) #10
  %220 = load i64, ptr %190, align 8, !tbaa !29
  %221 = add i64 %220, %218
  store i64 %221, ptr %190, align 8, !tbaa !29
  %222 = getelementptr inbounds nuw i8, ptr %200, i64 %218
  %223 = sub i64 %199, %218
  %224 = icmp eq i64 %223, 0
  br i1 %224, label %.loopexit10.i.i.i, label %197

.loopexit10.i.i.i:                                ; preds = %213, %191
  %225 = phi i64 [ %192, %191 ], [ %221, %213 ]
  %226 = getelementptr inbounds nuw i8, ptr %189, i64 16
  %227 = getelementptr inbounds nuw i8, ptr %189, i64 24
  br label %228

228:                                              ; preds = %249, %.loopexit10.i.i.i
  %229 = phi i64 [ %225, %.loopexit10.i.i.i ], [ %255, %249 ]
  %230 = phi ptr [ @.str.1, %.loopexit10.i.i.i ], [ %256, %249 ]
  %231 = load i64, ptr %189, align 8, !tbaa !30
  %232 = icmp eq i64 %229, %231
  %233 = load ptr, ptr %226, align 8, !tbaa !28
  br i1 %232, label %238, label %.thread.i.i.i

.thread.i.i.i:                                    ; preds = %228
  %234 = getelementptr inbounds nuw i8, ptr %233, i64 %229
  %235 = load i8, ptr %230, align 1
  store i8 %235, ptr %234, align 1
  %236 = load i64, ptr %190, align 8, !tbaa !29
  %237 = add i64 %236, 1
  store i64 %237, ptr %190, align 8, !tbaa !29
  br label %matmulsafe_main.exit

238:                                              ; preds = %228
  %239 = icmp eq ptr %233, null
  %240 = icmp eq i64 %229, 0
  %241 = or i1 %240, %239
  br i1 %241, label %249, label %242

242:                                              ; preds = %238
  %243 = load i32, ptr %227, align 8, !tbaa !25
  %244 = tail call i64 @"\01_write"(i32 noundef %243, ptr noundef nonnull %233, i64 noundef %229) #10
  store i64 0, ptr %190, align 8, !tbaa !29
  %245 = load i64, ptr %189, align 8, !tbaa !30
  %246 = load ptr, ptr %226, align 8, !tbaa !28
  %247 = icmp ne i64 %245, 0
  %248 = zext i1 %247 to i64
  br label %249

249:                                              ; preds = %242, %238
  %250 = phi ptr [ %246, %242 ], [ %233, %238 ]
  %251 = phi i64 [ 0, %242 ], [ %229, %238 ]
  %252 = phi i64 [ %248, %242 ], [ 0, %238 ]
  %253 = getelementptr inbounds nuw i8, ptr %250, i64 %251
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef align 1 %253, ptr noundef align 1 %230, i64 noundef %252, i1 noundef false) #10
  %254 = load i64, ptr %190, align 8, !tbaa !29
  %255 = add i64 %254, %252
  store i64 %255, ptr %190, align 8, !tbaa !29
  %256 = getelementptr inbounds nuw i8, ptr %230, i64 %252
  %257 = icmp eq i64 %252, 0
  br i1 %257, label %228, label %matmulsafe_main.exit

matmulsafe_main.exit:                             ; preds = %249, %.thread.i.i.i
  tail call void @free(ptr noundef nonnull %170)
  tail call void @free(ptr noundef nonnull %calloc.i)
  tail call void @free(ptr noundef nonnull %calloc72.i)
  tail call void @free(ptr noundef nonnull %calloc73.i)
  %258 = load ptr, ptr @stdout_buffer, align 8, !tbaa !21
  %259 = icmp eq ptr %258, null
  br i1 %259, label %260, label %271

260:                                              ; preds = %matmulsafe_main.exit
  %261 = tail call dereferenceable_or_null(32) ptr @malloc(i64 noundef 32) #11
  %262 = icmp eq ptr %261, null
  br i1 %262, label %263, label %264

263:                                              ; preds = %260
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

264:                                              ; preds = %260
  store <2 x i64> <i64 8192, i64 0>, ptr %261, align 8, !tbaa !23
  %265 = getelementptr inbounds nuw i8, ptr %261, i64 24
  store i32 1, ptr %265, align 8, !tbaa !25
  %266 = tail call dereferenceable_or_null(8192) ptr @malloc(i64 noundef 8192) #11
  %267 = getelementptr inbounds nuw i8, ptr %261, i64 16
  store ptr %266, ptr %267, align 8, !tbaa !28
  %268 = icmp eq ptr %266, null
  br i1 %268, label %269, label %270

269:                                              ; preds = %264
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

270:                                              ; preds = %264
  store ptr %261, ptr @stdout_buffer, align 8, !tbaa !21
  br label %275

271:                                              ; preds = %matmulsafe_main.exit
  %272 = getelementptr inbounds nuw i8, ptr %258, i64 16
  %273 = load ptr, ptr %272, align 8, !tbaa !28
  %274 = icmp eq ptr %273, null
  br i1 %274, label %mml_sys_flush.exit, label %275

275:                                              ; preds = %271, %270
  %276 = phi ptr [ %261, %270 ], [ %258, %271 ]
  %277 = phi ptr [ %266, %270 ], [ %273, %271 ]
  %278 = getelementptr inbounds nuw i8, ptr %276, i64 8
  %279 = load i64, ptr %278, align 8, !tbaa !29
  %280 = icmp eq i64 %279, 0
  br i1 %280, label %mml_sys_flush.exit, label %281

281:                                              ; preds = %275
  %282 = getelementptr inbounds nuw i8, ptr %276, i64 24
  %283 = load i32, ptr %282, align 8, !tbaa !25
  %284 = tail call i64 @"\01_write"(i32 noundef %283, ptr noundef nonnull %277, i64 noundef %279) #10
  store i64 0, ptr %278, align 8, !tbaa !29
  br label %mml_sys_flush.exit

mml_sys_flush.exit:                               ; preds = %271, %275, %281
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
