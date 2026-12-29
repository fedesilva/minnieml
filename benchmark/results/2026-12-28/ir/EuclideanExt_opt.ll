; ModuleID = 'EuclideanExt_opt.bc'
source_filename = "llvm-link"
target datalayout = "e-m:o-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-n32:64-S128-Fn32"
target triple = "arm64-apple-macosx26.0.0"

@str.0 = private unnamed_addr constant [10 x i8] c"Checksum: ", align 1
@.str.1 = private unnamed_addr constant [2 x i8] c"\0A\00", align 1
@.str.24 = private unnamed_addr constant [29 x i8] c"division result out of range\00", align 1
@.str.30 = private unnamed_addr constant [8 x i8] c"panic: \00", align 1
@.str.31 = private unnamed_addr constant [14 x i8] c"out of memory\00", align 1
@stdout_buffer = internal unnamed_addr global ptr null, align 8
@.str.32 = private unnamed_addr constant [27 x i8] c"length exceeds Int32 range\00", align 1

; Function Attrs: nounwind
define noundef i32 @main(i32 %0, ptr nofree readnone captures(none) %1) local_unnamed_addr #0 {
entry:
  %2 = alloca [10 x i8], align 1
  %3 = alloca [12 x i8], align 1
  br label %tailrec.else.9.i.i.preheader.i.i

tailrec.else.9.i.i.preheader.i.i:                 ; preds = %euclideanext_mod_inverse.exit.i.i, %entry
  %4 = phi i32 [ 0, %entry ], [ %36, %euclideanext_mod_inverse.exit.i.i ]
  %5 = phi i32 [ 2, %entry ], [ %35, %euclideanext_mod_inverse.exit.i.i ]
  br label %tailrec.else.9.i.i.i.i

tailrec.else.9.i.i.i.i:                           ; preds = %merge13.i.i.i.i, %tailrec.else.9.i.i.preheader.i.i
  %6 = phi i32 [ %13, %merge13.i.i.i.i ], [ 1, %tailrec.else.9.i.i.preheader.i.i ]
  %7 = phi i32 [ %16, %merge13.i.i.i.i ], [ 65537, %tailrec.else.9.i.i.preheader.i.i ]
  %8 = phi i32 [ %15, %merge13.i.i.i.i ], [ %5, %tailrec.else.9.i.i.preheader.i.i ]
  %9 = and i32 %7, -2147483647
  %10 = icmp eq i32 %9, 1
  br i1 %10, label %then11.i.i.i.i, label %merge13.i.i.i.i

then11.i.i.i.i:                                   ; preds = %tailrec.else.9.i.i.i.i
  %11 = mul i32 %8, %6
  %12 = srem i32 %11, 10007
  br label %merge13.i.i.i.i

merge13.i.i.i.i:                                  ; preds = %then11.i.i.i.i, %tailrec.else.9.i.i.i.i
  %13 = phi i32 [ %12, %then11.i.i.i.i ], [ %6, %tailrec.else.9.i.i.i.i ]
  %14 = mul i32 %8, %8
  %15 = srem i32 %14, 10007
  %16 = sdiv i32 %7, 2
  %.off.i.i.i.i = add nsw i32 %7, 1
  %17 = icmp ult i32 %.off.i.i.i.i, 3
  br i1 %17, label %tailrec.else.9.i.i1.i.i, label %tailrec.else.9.i.i.i.i

tailrec.else.9.i.i1.i.i:                          ; preds = %merge13.i.i.i.i, %__mml_int_divide.exit.i.i.i.i
  %18 = phi i32 [ %30, %__mml_int_divide.exit.i.i.i.i ], [ 0, %merge13.i.i.i.i ]
  %19 = phi i32 [ %18, %__mml_int_divide.exit.i.i.i.i ], [ 1, %merge13.i.i.i.i ]
  %20 = phi i32 [ %28, %__mml_int_divide.exit.i.i.i.i ], [ 10007, %merge13.i.i.i.i ]
  %21 = phi i32 [ %20, %__mml_int_divide.exit.i.i.i.i ], [ %13, %merge13.i.i.i.i ]
  %22 = icmp eq i32 %21, -2147483648
  %23 = icmp eq i32 %20, -1
  %24 = and i1 %23, %22
  br i1 %24, label %25, label %__mml_int_divide.exit.i.i.i.i

25:                                               ; preds = %tailrec.else.9.i.i1.i.i
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.24)
  unreachable

__mml_int_divide.exit.i.i.i.i:                    ; preds = %tailrec.else.9.i.i1.i.i
  %26 = sdiv i32 %21, %20
  %27 = mul i32 %26, %20
  %28 = sub i32 %21, %27
  %29 = mul i32 %26, %18
  %30 = sub i32 %19, %29
  %31 = icmp eq i32 %28, 0
  br i1 %31, label %euclideanext_mod_inverse.exit.i.i, label %tailrec.else.9.i.i1.i.i

euclideanext_mod_inverse.exit.i.i:                ; preds = %__mml_int_divide.exit.i.i.i.i
  %32 = icmp slt i32 %18, 0
  %33 = add i32 %18, 10007
  %34 = select i1 %32, i32 %33, i32 %18
  %35 = add nuw nsw i32 %5, 1
  %36 = add i32 %34, %4
  %exitcond.i.i = icmp eq i32 %35, 10000
  br i1 %exitcond.i.i, label %euclideanext_rsa_bench_loop.exit.i, label %tailrec.else.9.i.i.preheader.i.i

euclideanext_rsa_bench_loop.exit.i:               ; preds = %euclideanext_mod_inverse.exit.i.i
  call void @llvm.lifetime.start.p0(ptr nonnull %3) #9
  call void @llvm.lifetime.start.p0(ptr nonnull %2) #9
  %37 = icmp slt i32 %36, 0
  br i1 %37, label %38, label %41

38:                                               ; preds = %euclideanext_rsa_bench_loop.exit.i
  %39 = getelementptr inbounds nuw i8, ptr %3, i64 1
  store i8 45, ptr %3, align 1, !tbaa !10
  %40 = sub i32 0, %36
  br label %41

41:                                               ; preds = %38, %euclideanext_rsa_bench_loop.exit.i
  %42 = phi ptr [ %39, %38 ], [ %3, %euclideanext_rsa_bench_loop.exit.i ]
  %43 = phi i64 [ 1, %38 ], [ 0, %euclideanext_rsa_bench_loop.exit.i ]
  %44 = phi i32 [ %40, %38 ], [ %36, %euclideanext_rsa_bench_loop.exit.i ]
  br label %45

45:                                               ; preds = %45, %41
  %46 = phi i32 [ %44, %41 ], [ %48, %45 ]
  %47 = phi i64 [ 0, %41 ], [ %53, %45 ]
  %48 = udiv i32 %46, 10
  %49 = mul i32 %48, 246
  %50 = add i32 %49, %46
  %51 = trunc i32 %50 to i8
  %52 = add i8 %51, 48
  %53 = add i64 %47, 1
  %54 = getelementptr inbounds nuw i8, ptr %2, i64 %47
  store i8 %52, ptr %54, align 1, !tbaa !10
  %55 = icmp ult i32 %46, 10
  br i1 %55, label %56, label %45, !llvm.loop !11

56:                                               ; preds = %45
  %57 = add i64 %53, %43
  %58 = icmp ugt i64 %57, 11
  br i1 %58, label %.loopexit.i.i.i, label %59

59:                                               ; preds = %56
  %60 = icmp eq i64 %53, 0
  br i1 %60, label %.loopexit.i.i.i, label %61

61:                                               ; preds = %59
  %62 = icmp ult i64 %53, 8
  br i1 %62, label %.preheader, label %63

63:                                               ; preds = %61
  %64 = icmp ult i64 %53, 64
  br i1 %64, label %96, label %65

65:                                               ; preds = %63
  %66 = and i64 %53, -64
  br label %67

67:                                               ; preds = %67, %65
  %68 = phi i64 [ 0, %65 ], [ %87, %67 ]
  %69 = sub i64 %47, %68
  %70 = getelementptr inbounds nuw i8, ptr %2, i64 %69
  %71 = getelementptr inbounds i8, ptr %70, i64 -15
  %72 = getelementptr inbounds i8, ptr %70, i64 -31
  %73 = getelementptr inbounds i8, ptr %70, i64 -47
  %74 = getelementptr inbounds i8, ptr %70, i64 -63
  %75 = load <16 x i8>, ptr %71, align 1, !tbaa !10
  %76 = load <16 x i8>, ptr %72, align 1, !tbaa !10
  %77 = load <16 x i8>, ptr %73, align 1, !tbaa !10
  %78 = load <16 x i8>, ptr %74, align 1, !tbaa !10
  %79 = shufflevector <16 x i8> %75, <16 x i8> poison, <16 x i32> <i32 15, i32 14, i32 13, i32 12, i32 11, i32 10, i32 9, i32 8, i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %80 = shufflevector <16 x i8> %76, <16 x i8> poison, <16 x i32> <i32 15, i32 14, i32 13, i32 12, i32 11, i32 10, i32 9, i32 8, i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %81 = shufflevector <16 x i8> %77, <16 x i8> poison, <16 x i32> <i32 15, i32 14, i32 13, i32 12, i32 11, i32 10, i32 9, i32 8, i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %82 = shufflevector <16 x i8> %78, <16 x i8> poison, <16 x i32> <i32 15, i32 14, i32 13, i32 12, i32 11, i32 10, i32 9, i32 8, i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %83 = getelementptr inbounds nuw i8, ptr %42, i64 %68
  %84 = getelementptr inbounds nuw i8, ptr %83, i64 16
  %85 = getelementptr inbounds nuw i8, ptr %83, i64 32
  %86 = getelementptr inbounds nuw i8, ptr %83, i64 48
  store <16 x i8> %79, ptr %83, align 1, !tbaa !10
  store <16 x i8> %80, ptr %84, align 1, !tbaa !10
  store <16 x i8> %81, ptr %85, align 1, !tbaa !10
  store <16 x i8> %82, ptr %86, align 1, !tbaa !10
  %87 = add nuw i64 %68, 64
  %88 = icmp eq i64 %87, %66
  br i1 %88, label %89, label %67, !llvm.loop !13

89:                                               ; preds = %67
  %90 = or disjoint i64 %66, %43
  %91 = icmp eq i64 %53, %66
  br i1 %91, label %.loopexit.i.i.i, label %92

92:                                               ; preds = %89
  %93 = and i64 %53, 63
  %94 = and i64 %53, 56
  %95 = icmp eq i64 %94, 0
  br i1 %95, label %.preheader, label %96, !prof !16

96:                                               ; preds = %92, %63
  %97 = phi i64 [ %66, %92 ], [ 0, %63 ]
  %98 = and i64 %53, -8
  br label %99

99:                                               ; preds = %99, %96
  %100 = phi i64 [ %97, %96 ], [ %107, %99 ]
  %101 = sub i64 %47, %100
  %102 = getelementptr inbounds nuw i8, ptr %2, i64 %101
  %103 = getelementptr inbounds i8, ptr %102, i64 -7
  %104 = load <8 x i8>, ptr %103, align 1, !tbaa !10
  %105 = shufflevector <8 x i8> %104, <8 x i8> poison, <8 x i32> <i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %106 = getelementptr inbounds nuw i8, ptr %42, i64 %100
  store <8 x i8> %105, ptr %106, align 1, !tbaa !10
  %107 = add nuw i64 %100, 8
  %108 = icmp eq i64 %107, %98
  br i1 %108, label %109, label %99, !llvm.loop !17

109:                                              ; preds = %99
  %110 = and i64 %53, 7
  %111 = or disjoint i64 %98, %43
  %112 = icmp eq i64 %53, %98
  br i1 %112, label %.loopexit.i.i.i, label %.preheader

.preheader:                                       ; preds = %109, %92, %61
  %.ph = phi i64 [ %110, %109 ], [ %93, %92 ], [ %53, %61 ]
  %.ph81 = phi i64 [ %111, %109 ], [ %90, %92 ], [ %43, %61 ]
  br label %113

113:                                              ; preds = %.preheader, %113
  %114 = phi i64 [ %116, %113 ], [ %.ph, %.preheader ]
  %115 = phi i64 [ %119, %113 ], [ %.ph81, %.preheader ]
  %116 = add i64 %114, -1
  %117 = getelementptr inbounds nuw i8, ptr %2, i64 %116
  %118 = load i8, ptr %117, align 1, !tbaa !10
  %119 = add i64 %115, 1
  %120 = getelementptr inbounds nuw i8, ptr %3, i64 %115
  store i8 %118, ptr %120, align 1, !tbaa !10
  %121 = icmp eq i64 %116, 0
  br i1 %121, label %.loopexit.i.i.i, label %113, !llvm.loop !18

.loopexit.i.i.i:                                  ; preds = %113, %109, %89, %59, %56
  %122 = phi i64 [ 0, %56 ], [ %43, %59 ], [ %111, %109 ], [ %90, %89 ], [ %119, %113 ]
  call void @llvm.lifetime.end.p0(ptr nonnull %2) #9
  %123 = add i64 %122, 1
  %124 = tail call ptr @malloc(i64 noundef %123) #10
  %125 = icmp eq ptr %124, null
  br i1 %125, label %126, label %127

126:                                              ; preds = %.loopexit.i.i.i
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

127:                                              ; preds = %.loopexit.i.i.i
  call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %124, ptr noundef nonnull align 1 %3, i64 noundef %122, i1 noundef false) #9
  %128 = getelementptr inbounds nuw i8, ptr %124, i64 %122
  store i8 0, ptr %128, align 1, !tbaa !10
  call void @llvm.lifetime.end.p0(ptr nonnull %3) #9
  %sext.i = shl i64 %122, 32
  %129 = ashr exact i64 %sext.i, 32
  %130 = add nsw i64 %129, 10
  %131 = icmp ugt i64 %130, 2147483647
  br i1 %131, label %132, label %133

132:                                              ; preds = %127
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.32)
  unreachable

133:                                              ; preds = %127
  %134 = add nsw i64 %129, 11
  %135 = tail call ptr @malloc(i64 noundef %134) #10
  %136 = icmp eq ptr %135, null
  br i1 %136, label %137, label %euclideanext__anon_130.exit.i

137:                                              ; preds = %133
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

euclideanext__anon_130.exit.i:                    ; preds = %133
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 dereferenceable(10) %135, ptr noundef nonnull align 1 dereferenceable(10) @str.0, i64 noundef 10, i1 noundef false) #9
  %138 = getelementptr inbounds nuw i8, ptr %135, i64 10
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %138, ptr noundef nonnull align 1 %124, i64 noundef %129, i1 noundef false) #9
  %139 = getelementptr inbounds nuw i8, ptr %135, i64 %130
  store i8 0, ptr %139, align 1, !tbaa !10
  tail call void @free(ptr noundef nonnull %124)
  %140 = load ptr, ptr @stdout_buffer, align 8, !tbaa !19
  %141 = icmp eq ptr %140, null
  br i1 %141, label %142, label %153

142:                                              ; preds = %euclideanext__anon_130.exit.i
  %143 = tail call dereferenceable_or_null(32) ptr @malloc(i64 noundef 32) #10
  %144 = icmp eq ptr %143, null
  br i1 %144, label %145, label %146

145:                                              ; preds = %142
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

146:                                              ; preds = %142
  store <2 x i64> <i64 8192, i64 0>, ptr %143, align 8, !tbaa !21
  %147 = getelementptr inbounds nuw i8, ptr %143, i64 24
  store i32 1, ptr %147, align 8, !tbaa !23
  %148 = tail call dereferenceable_or_null(8192) ptr @malloc(i64 noundef 8192) #10
  %149 = getelementptr inbounds nuw i8, ptr %143, i64 16
  store ptr %148, ptr %149, align 8, !tbaa !26
  %150 = icmp eq ptr %148, null
  br i1 %150, label %151, label %152

151:                                              ; preds = %146
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

152:                                              ; preds = %146
  store ptr %143, ptr @stdout_buffer, align 8, !tbaa !19
  br label %153

153:                                              ; preds = %152, %euclideanext__anon_130.exit.i
  %154 = phi ptr [ %143, %152 ], [ %140, %euclideanext__anon_130.exit.i ]
  %.not.i = icmp eq i64 %130, 0
  %155 = getelementptr inbounds nuw i8, ptr %154, i64 8
  br i1 %.not.i, label %156, label %158

156:                                              ; preds = %153
  %157 = load i64, ptr %155, align 8, !tbaa !27
  br label %.loopexit10.i.i.i

158:                                              ; preds = %153
  %159 = getelementptr inbounds nuw i8, ptr %154, i64 16
  %160 = getelementptr inbounds nuw i8, ptr %154, i64 24
  %161 = load i64, ptr %155, align 8, !tbaa !27
  br label %162

162:                                              ; preds = %178, %158
  %163 = phi i64 [ %186, %178 ], [ %161, %158 ]
  %164 = phi i64 [ %188, %178 ], [ %130, %158 ]
  %165 = phi ptr [ %187, %178 ], [ %135, %158 ]
  %166 = load i64, ptr %154, align 8, !tbaa !28
  %167 = icmp eq i64 %163, %166
  %168 = load ptr, ptr %159, align 8, !tbaa !26
  br i1 %167, label %169, label %178

169:                                              ; preds = %162
  %170 = icmp eq ptr %168, null
  %171 = icmp eq i64 %163, 0
  %172 = or i1 %171, %170
  br i1 %172, label %178, label %173

173:                                              ; preds = %169
  %174 = load i32, ptr %160, align 8, !tbaa !23
  %175 = tail call i64 @"\01_write"(i32 noundef %174, ptr noundef nonnull %168, i64 noundef %163) #9
  store i64 0, ptr %155, align 8, !tbaa !27
  %176 = load i64, ptr %154, align 8, !tbaa !28
  %177 = load ptr, ptr %159, align 8, !tbaa !26
  br label %178

178:                                              ; preds = %173, %169, %162
  %179 = phi ptr [ %177, %173 ], [ %168, %169 ], [ %168, %162 ]
  %180 = phi i64 [ 0, %173 ], [ %163, %169 ], [ %163, %162 ]
  %181 = phi i64 [ %176, %173 ], [ %163, %169 ], [ %166, %162 ]
  %182 = sub i64 %181, %180
  %183 = tail call i64 @llvm.umin.i64(i64 %164, i64 %182)
  %184 = getelementptr inbounds nuw i8, ptr %179, i64 %180
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef align 1 %184, ptr noundef align 1 %165, i64 noundef %183, i1 noundef false) #9
  %185 = load i64, ptr %155, align 8, !tbaa !27
  %186 = add i64 %185, %183
  store i64 %186, ptr %155, align 8, !tbaa !27
  %187 = getelementptr inbounds nuw i8, ptr %165, i64 %183
  %188 = sub i64 %164, %183
  %189 = icmp eq i64 %188, 0
  br i1 %189, label %.loopexit10.i.i.i, label %162

.loopexit10.i.i.i:                                ; preds = %178, %156
  %190 = phi i64 [ %157, %156 ], [ %186, %178 ]
  %191 = getelementptr inbounds nuw i8, ptr %154, i64 16
  %192 = getelementptr inbounds nuw i8, ptr %154, i64 24
  br label %193

193:                                              ; preds = %214, %.loopexit10.i.i.i
  %194 = phi i64 [ %190, %.loopexit10.i.i.i ], [ %220, %214 ]
  %195 = phi ptr [ @.str.1, %.loopexit10.i.i.i ], [ %221, %214 ]
  %196 = load i64, ptr %154, align 8, !tbaa !28
  %197 = icmp eq i64 %194, %196
  %198 = load ptr, ptr %191, align 8, !tbaa !26
  br i1 %197, label %203, label %.thread.i.i.i

.thread.i.i.i:                                    ; preds = %193
  %199 = getelementptr inbounds nuw i8, ptr %198, i64 %194
  %200 = load i8, ptr %195, align 1
  store i8 %200, ptr %199, align 1
  %201 = load i64, ptr %155, align 8, !tbaa !27
  %202 = add i64 %201, 1
  store i64 %202, ptr %155, align 8, !tbaa !27
  br label %euclideanext_main.exit

203:                                              ; preds = %193
  %204 = icmp eq ptr %198, null
  %205 = icmp eq i64 %194, 0
  %206 = or i1 %205, %204
  br i1 %206, label %214, label %207

207:                                              ; preds = %203
  %208 = load i32, ptr %192, align 8, !tbaa !23
  %209 = tail call i64 @"\01_write"(i32 noundef %208, ptr noundef nonnull %198, i64 noundef %194) #9
  store i64 0, ptr %155, align 8, !tbaa !27
  %210 = load i64, ptr %154, align 8, !tbaa !28
  %211 = load ptr, ptr %191, align 8, !tbaa !26
  %212 = icmp ne i64 %210, 0
  %213 = zext i1 %212 to i64
  br label %214

214:                                              ; preds = %207, %203
  %215 = phi ptr [ %211, %207 ], [ %198, %203 ]
  %216 = phi i64 [ 0, %207 ], [ %194, %203 ]
  %217 = phi i64 [ %213, %207 ], [ 0, %203 ]
  %218 = getelementptr inbounds nuw i8, ptr %215, i64 %216
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef align 1 %218, ptr noundef align 1 %195, i64 noundef %217, i1 noundef false) #9
  %219 = load i64, ptr %155, align 8, !tbaa !27
  %220 = add i64 %219, %217
  store i64 %220, ptr %155, align 8, !tbaa !27
  %221 = getelementptr inbounds nuw i8, ptr %195, i64 %217
  %222 = icmp eq i64 %217, 0
  br i1 %222, label %193, label %euclideanext_main.exit

euclideanext_main.exit:                           ; preds = %214, %.thread.i.i.i
  tail call void @free(ptr noundef nonnull %135)
  %223 = load ptr, ptr @stdout_buffer, align 8, !tbaa !19
  %224 = icmp eq ptr %223, null
  br i1 %224, label %225, label %236

225:                                              ; preds = %euclideanext_main.exit
  %226 = tail call dereferenceable_or_null(32) ptr @malloc(i64 noundef 32) #10
  %227 = icmp eq ptr %226, null
  br i1 %227, label %228, label %229

228:                                              ; preds = %225
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

229:                                              ; preds = %225
  store <2 x i64> <i64 8192, i64 0>, ptr %226, align 8, !tbaa !21
  %230 = getelementptr inbounds nuw i8, ptr %226, i64 24
  store i32 1, ptr %230, align 8, !tbaa !23
  %231 = tail call dereferenceable_or_null(8192) ptr @malloc(i64 noundef 8192) #10
  %232 = getelementptr inbounds nuw i8, ptr %226, i64 16
  store ptr %231, ptr %232, align 8, !tbaa !26
  %233 = icmp eq ptr %231, null
  br i1 %233, label %234, label %235

234:                                              ; preds = %229
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

235:                                              ; preds = %229
  store ptr %226, ptr @stdout_buffer, align 8, !tbaa !19
  br label %240

236:                                              ; preds = %euclideanext_main.exit
  %237 = getelementptr inbounds nuw i8, ptr %223, i64 16
  %238 = load ptr, ptr %237, align 8, !tbaa !26
  %239 = icmp eq ptr %238, null
  br i1 %239, label %mml_sys_flush.exit, label %240

240:                                              ; preds = %236, %235
  %241 = phi ptr [ %226, %235 ], [ %223, %236 ]
  %242 = phi ptr [ %231, %235 ], [ %238, %236 ]
  %243 = getelementptr inbounds nuw i8, ptr %241, i64 8
  %244 = load i64, ptr %243, align 8, !tbaa !27
  %245 = icmp eq i64 %244, 0
  br i1 %245, label %mml_sys_flush.exit, label %246

246:                                              ; preds = %240
  %247 = getelementptr inbounds nuw i8, ptr %241, i64 24
  %248 = load i32, ptr %247, align 8, !tbaa !23
  %249 = tail call i64 @"\01_write"(i32 noundef %248, ptr noundef nonnull %242, i64 noundef %244) #9
  store i64 0, ptr %243, align 8, !tbaa !27
  br label %mml_sys_flush.exit

mml_sys_flush.exit:                               ; preds = %236, %240, %246
  ret i32 0
}

; Function Attrs: mustprogress nofree nounwind willreturn allockind("alloc,uninitialized") allocsize(0) memory(inaccessiblemem: readwrite, errnomem: write)
declare noalias noundef ptr @malloc(i64 noundef) local_unnamed_addr #1

; Function Attrs: cold noreturn nounwind ssp uwtable(sync)
define internal fastcc void @mml_panic(ptr noundef %0) unnamed_addr #2 {
  %2 = tail call i64 @"\01_write"(i32 noundef 2, ptr noundef nonnull @.str.30, i64 noundef 7) #9
  %3 = tail call i64 @strlen(ptr noundef nonnull dereferenceable(1) %0) #9
  %4 = tail call i64 @"\01_write"(i32 noundef 2, ptr noundef nonnull %0, i64 noundef %3) #9
  %5 = tail call i64 @"\01_write"(i32 noundef 2, ptr noundef nonnull @.str.1, i64 noundef 1) #9
  tail call void @abort() #11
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

attributes #0 = { nounwind "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #1 = { mustprogress nofree nounwind willreturn allockind("alloc,uninitialized") allocsize(0) memory(inaccessiblemem: readwrite, errnomem: write) "alloc-family"="malloc" "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #2 = { cold noreturn nounwind ssp uwtable(sync) "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #3 = { "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #4 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: read) "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #5 = { cold nofree noreturn nounwind "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #6 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #7 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #8 = { mustprogress nounwind willreturn allockind("free") memory(argmem: readwrite, inaccessiblemem: readwrite) "alloc-family"="malloc" "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #9 = { nounwind }
attributes #10 = { allocsize(0) }
attributes #11 = { cold noreturn nounwind }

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
!11 = distinct !{!11, !12}
!12 = !{!"llvm.loop.mustprogress"}
!13 = distinct !{!13, !12, !14, !15}
!14 = !{!"llvm.loop.isvectorized", i32 1}
!15 = !{!"llvm.loop.unroll.runtime.disable"}
!16 = !{!"branch_weights", i32 8, i32 56}
!17 = distinct !{!17, !12, !14, !15}
!18 = distinct !{!18, !12, !15, !14}
!19 = !{!20, !20, i64 0}
!20 = !{!"any pointer", !4, i64 0}
!21 = !{!22, !22, i64 0}
!22 = !{!"long", !4, i64 0}
!23 = !{!24, !3, i64 24}
!24 = !{!"", !22, i64 0, !22, i64 8, !25, i64 16, !3, i64 24}
!25 = !{!"p1 omnipotent char", !20, i64 0}
!26 = !{!24, !25, i64 16}
!27 = !{!24, !22, i64 8}
!28 = !{!24, !22, i64 0}
