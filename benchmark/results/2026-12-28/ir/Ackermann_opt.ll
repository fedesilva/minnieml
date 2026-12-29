; ModuleID = 'Ackermann_opt.bc'
source_filename = "llvm-link"
target datalayout = "e-m:o-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-n32:64-S128-Fn32"
target triple = "arm64-apple-macosx26.0.0"

@str.0 = private unnamed_addr constant [19 x i8] c"ackermann(3, 10) = ", align 1
@.str.1 = private unnamed_addr constant [2 x i8] c"\0A\00", align 1
@.str.30 = private unnamed_addr constant [8 x i8] c"panic: \00", align 1
@.str.31 = private unnamed_addr constant [14 x i8] c"out of memory\00", align 1
@stdout_buffer = internal unnamed_addr global ptr null, align 8
@.str.32 = private unnamed_addr constant [27 x i8] c"length exceeds Int32 range\00", align 1

; Function Attrs: nofree nosync nounwind memory(none)
define internal fastcc i32 @ackermann_ackermann(i32 range(i32 1, 0) %0, i32 range(i32 0, -1) %1) unnamed_addr #0 {
entry:
  br label %tailrec.else.5

tailrec.then.5:                                   ; preds = %loop.header.backedge
  %2 = add i32 %.be2, 1
  ret i32 %2

tailrec.else.5:                                   ; preds = %entry, %loop.header.backedge
  %3 = phi i32 [ %1, %entry ], [ %.be2, %loop.header.backedge ]
  %4 = phi i32 [ %0, %entry ], [ %.be, %loop.header.backedge ]
  %5 = icmp eq i32 %3, 0
  br i1 %5, label %loop.header.backedge, label %tailrec.else.8

loop.header.backedge:                             ; preds = %tailrec.else.5, %tailrec.else.8
  %.be2 = phi i32 [ %8, %tailrec.else.8 ], [ 1, %tailrec.else.5 ]
  %.be = add i32 %4, -1
  %6 = icmp eq i32 %.be, 0
  br i1 %6, label %tailrec.then.5, label %tailrec.else.5

tailrec.else.8:                                   ; preds = %tailrec.else.5
  %7 = add i32 %3, -1
  %8 = tail call fastcc i32 @ackermann_ackermann(i32 %4, i32 %7)
  br label %loop.header.backedge
}

; Function Attrs: nounwind
define noundef i32 @main(i32 %0, ptr nofree readnone captures(none) %1) local_unnamed_addr #1 {
entry:
  %2 = alloca [10 x i8], align 1
  %3 = alloca [12 x i8], align 1
  %4 = tail call fastcc i32 @ackermann_ackermann(i32 3, i32 10)
  call void @llvm.lifetime.start.p0(ptr nonnull %3) #10
  call void @llvm.lifetime.start.p0(ptr nonnull %2) #10
  %5 = icmp slt i32 %4, 0
  br i1 %5, label %6, label %9

6:                                                ; preds = %entry
  %7 = getelementptr inbounds nuw i8, ptr %3, i64 1
  store i8 45, ptr %3, align 1, !tbaa !10
  %8 = sub i32 0, %4
  br label %9

9:                                                ; preds = %6, %entry
  %10 = phi ptr [ %7, %6 ], [ %3, %entry ]
  %11 = phi i64 [ 1, %6 ], [ 0, %entry ]
  %12 = phi i32 [ %8, %6 ], [ %4, %entry ]
  br label %13

13:                                               ; preds = %13, %9
  %14 = phi i32 [ %12, %9 ], [ %16, %13 ]
  %15 = phi i64 [ 0, %9 ], [ %21, %13 ]
  %16 = udiv i32 %14, 10
  %17 = mul i32 %16, 246
  %18 = add i32 %17, %14
  %19 = trunc i32 %18 to i8
  %20 = add i8 %19, 48
  %21 = add i64 %15, 1
  %22 = getelementptr inbounds nuw i8, ptr %2, i64 %15
  store i8 %20, ptr %22, align 1, !tbaa !10
  %23 = icmp ult i32 %14, 10
  br i1 %23, label %24, label %13, !llvm.loop !11

24:                                               ; preds = %13
  %25 = add i64 %21, %11
  %26 = icmp ugt i64 %25, 11
  br i1 %26, label %.loopexit.i.i.i, label %27

27:                                               ; preds = %24
  %28 = icmp eq i64 %21, 0
  br i1 %28, label %.loopexit.i.i.i, label %29

29:                                               ; preds = %27
  %30 = icmp ult i64 %21, 8
  br i1 %30, label %.preheader, label %31

31:                                               ; preds = %29
  %32 = icmp ult i64 %21, 64
  br i1 %32, label %64, label %33

33:                                               ; preds = %31
  %34 = and i64 %21, -64
  br label %35

35:                                               ; preds = %35, %33
  %36 = phi i64 [ 0, %33 ], [ %55, %35 ]
  %37 = sub i64 %15, %36
  %38 = getelementptr inbounds nuw i8, ptr %2, i64 %37
  %39 = getelementptr inbounds i8, ptr %38, i64 -15
  %40 = getelementptr inbounds i8, ptr %38, i64 -31
  %41 = getelementptr inbounds i8, ptr %38, i64 -47
  %42 = getelementptr inbounds i8, ptr %38, i64 -63
  %43 = load <16 x i8>, ptr %39, align 1, !tbaa !10
  %44 = load <16 x i8>, ptr %40, align 1, !tbaa !10
  %45 = load <16 x i8>, ptr %41, align 1, !tbaa !10
  %46 = load <16 x i8>, ptr %42, align 1, !tbaa !10
  %47 = shufflevector <16 x i8> %43, <16 x i8> poison, <16 x i32> <i32 15, i32 14, i32 13, i32 12, i32 11, i32 10, i32 9, i32 8, i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %48 = shufflevector <16 x i8> %44, <16 x i8> poison, <16 x i32> <i32 15, i32 14, i32 13, i32 12, i32 11, i32 10, i32 9, i32 8, i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %49 = shufflevector <16 x i8> %45, <16 x i8> poison, <16 x i32> <i32 15, i32 14, i32 13, i32 12, i32 11, i32 10, i32 9, i32 8, i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %50 = shufflevector <16 x i8> %46, <16 x i8> poison, <16 x i32> <i32 15, i32 14, i32 13, i32 12, i32 11, i32 10, i32 9, i32 8, i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %51 = getelementptr inbounds nuw i8, ptr %10, i64 %36
  %52 = getelementptr inbounds nuw i8, ptr %51, i64 16
  %53 = getelementptr inbounds nuw i8, ptr %51, i64 32
  %54 = getelementptr inbounds nuw i8, ptr %51, i64 48
  store <16 x i8> %47, ptr %51, align 1, !tbaa !10
  store <16 x i8> %48, ptr %52, align 1, !tbaa !10
  store <16 x i8> %49, ptr %53, align 1, !tbaa !10
  store <16 x i8> %50, ptr %54, align 1, !tbaa !10
  %55 = add nuw i64 %36, 64
  %56 = icmp eq i64 %55, %34
  br i1 %56, label %57, label %35, !llvm.loop !13

57:                                               ; preds = %35
  %58 = or disjoint i64 %34, %11
  %59 = icmp eq i64 %21, %34
  br i1 %59, label %.loopexit.i.i.i, label %60

60:                                               ; preds = %57
  %61 = and i64 %21, 63
  %62 = and i64 %21, 56
  %63 = icmp eq i64 %62, 0
  br i1 %63, label %.preheader, label %64, !prof !16

64:                                               ; preds = %60, %31
  %65 = phi i64 [ %34, %60 ], [ 0, %31 ]
  %66 = and i64 %21, -8
  br label %67

67:                                               ; preds = %67, %64
  %68 = phi i64 [ %65, %64 ], [ %75, %67 ]
  %69 = sub i64 %15, %68
  %70 = getelementptr inbounds nuw i8, ptr %2, i64 %69
  %71 = getelementptr inbounds i8, ptr %70, i64 -7
  %72 = load <8 x i8>, ptr %71, align 1, !tbaa !10
  %73 = shufflevector <8 x i8> %72, <8 x i8> poison, <8 x i32> <i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %74 = getelementptr inbounds nuw i8, ptr %10, i64 %68
  store <8 x i8> %73, ptr %74, align 1, !tbaa !10
  %75 = add nuw i64 %68, 8
  %76 = icmp eq i64 %75, %66
  br i1 %76, label %77, label %67, !llvm.loop !17

77:                                               ; preds = %67
  %78 = and i64 %21, 7
  %79 = or disjoint i64 %66, %11
  %80 = icmp eq i64 %21, %66
  br i1 %80, label %.loopexit.i.i.i, label %.preheader

.preheader:                                       ; preds = %77, %60, %29
  %.ph = phi i64 [ %78, %77 ], [ %61, %60 ], [ %21, %29 ]
  %.ph63 = phi i64 [ %79, %77 ], [ %58, %60 ], [ %11, %29 ]
  br label %81

81:                                               ; preds = %.preheader, %81
  %82 = phi i64 [ %84, %81 ], [ %.ph, %.preheader ]
  %83 = phi i64 [ %87, %81 ], [ %.ph63, %.preheader ]
  %84 = add i64 %82, -1
  %85 = getelementptr inbounds nuw i8, ptr %2, i64 %84
  %86 = load i8, ptr %85, align 1, !tbaa !10
  %87 = add i64 %83, 1
  %88 = getelementptr inbounds nuw i8, ptr %3, i64 %83
  store i8 %86, ptr %88, align 1, !tbaa !10
  %89 = icmp eq i64 %84, 0
  br i1 %89, label %.loopexit.i.i.i, label %81, !llvm.loop !18

.loopexit.i.i.i:                                  ; preds = %81, %77, %57, %27, %24
  %90 = phi i64 [ 0, %24 ], [ %11, %27 ], [ %79, %77 ], [ %58, %57 ], [ %87, %81 ]
  call void @llvm.lifetime.end.p0(ptr nonnull %2) #10
  %91 = add i64 %90, 1
  %92 = tail call ptr @malloc(i64 noundef %91) #11
  %93 = icmp eq ptr %92, null
  br i1 %93, label %94, label %95

94:                                               ; preds = %.loopexit.i.i.i
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

95:                                               ; preds = %.loopexit.i.i.i
  call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %92, ptr noundef nonnull align 1 %3, i64 noundef %90, i1 noundef false) #10
  %96 = getelementptr inbounds nuw i8, ptr %92, i64 %90
  store i8 0, ptr %96, align 1, !tbaa !10
  call void @llvm.lifetime.end.p0(ptr nonnull %3) #10
  %sext.i = shl i64 %90, 32
  %97 = ashr exact i64 %sext.i, 32
  %98 = add nsw i64 %97, 19
  %99 = icmp ugt i64 %98, 2147483647
  br i1 %99, label %100, label %101

100:                                              ; preds = %95
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.32)
  unreachable

101:                                              ; preds = %95
  %102 = add nsw i64 %97, 20
  %103 = tail call ptr @malloc(i64 noundef %102) #11
  %104 = icmp eq ptr %103, null
  br i1 %104, label %105, label %ackermann__anon_125.exit.i

105:                                              ; preds = %101
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

ackermann__anon_125.exit.i:                       ; preds = %101
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 dereferenceable(19) %103, ptr noundef nonnull align 1 dereferenceable(19) @str.0, i64 noundef 19, i1 noundef false) #10
  %106 = getelementptr inbounds nuw i8, ptr %103, i64 19
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %106, ptr noundef nonnull align 1 %92, i64 noundef %97, i1 noundef false) #10
  %107 = getelementptr inbounds nuw i8, ptr %103, i64 %98
  store i8 0, ptr %107, align 1, !tbaa !10
  tail call void @free(ptr noundef nonnull %92)
  %108 = load ptr, ptr @stdout_buffer, align 8, !tbaa !19
  %109 = icmp eq ptr %108, null
  br i1 %109, label %110, label %121

110:                                              ; preds = %ackermann__anon_125.exit.i
  %111 = tail call dereferenceable_or_null(32) ptr @malloc(i64 noundef 32) #11
  %112 = icmp eq ptr %111, null
  br i1 %112, label %113, label %114

113:                                              ; preds = %110
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

114:                                              ; preds = %110
  store <2 x i64> <i64 8192, i64 0>, ptr %111, align 8, !tbaa !21
  %115 = getelementptr inbounds nuw i8, ptr %111, i64 24
  store i32 1, ptr %115, align 8, !tbaa !23
  %116 = tail call dereferenceable_or_null(8192) ptr @malloc(i64 noundef 8192) #11
  %117 = getelementptr inbounds nuw i8, ptr %111, i64 16
  store ptr %116, ptr %117, align 8, !tbaa !26
  %118 = icmp eq ptr %116, null
  br i1 %118, label %119, label %120

119:                                              ; preds = %114
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

120:                                              ; preds = %114
  store ptr %111, ptr @stdout_buffer, align 8, !tbaa !19
  br label %121

121:                                              ; preds = %120, %ackermann__anon_125.exit.i
  %122 = phi ptr [ %111, %120 ], [ %108, %ackermann__anon_125.exit.i ]
  %.not.i = icmp eq i64 %98, 0
  %123 = getelementptr inbounds nuw i8, ptr %122, i64 8
  br i1 %.not.i, label %124, label %126

124:                                              ; preds = %121
  %125 = load i64, ptr %123, align 8, !tbaa !27
  br label %.loopexit10.i.i.i

126:                                              ; preds = %121
  %127 = getelementptr inbounds nuw i8, ptr %122, i64 16
  %128 = getelementptr inbounds nuw i8, ptr %122, i64 24
  %129 = load i64, ptr %123, align 8, !tbaa !27
  br label %130

130:                                              ; preds = %146, %126
  %131 = phi i64 [ %154, %146 ], [ %129, %126 ]
  %132 = phi i64 [ %156, %146 ], [ %98, %126 ]
  %133 = phi ptr [ %155, %146 ], [ %103, %126 ]
  %134 = load i64, ptr %122, align 8, !tbaa !28
  %135 = icmp eq i64 %131, %134
  %136 = load ptr, ptr %127, align 8, !tbaa !26
  br i1 %135, label %137, label %146

137:                                              ; preds = %130
  %138 = icmp eq ptr %136, null
  %139 = icmp eq i64 %131, 0
  %140 = or i1 %139, %138
  br i1 %140, label %146, label %141

141:                                              ; preds = %137
  %142 = load i32, ptr %128, align 8, !tbaa !23
  %143 = tail call i64 @"\01_write"(i32 noundef %142, ptr noundef nonnull %136, i64 noundef %131) #10
  store i64 0, ptr %123, align 8, !tbaa !27
  %144 = load i64, ptr %122, align 8, !tbaa !28
  %145 = load ptr, ptr %127, align 8, !tbaa !26
  br label %146

146:                                              ; preds = %141, %137, %130
  %147 = phi ptr [ %145, %141 ], [ %136, %137 ], [ %136, %130 ]
  %148 = phi i64 [ 0, %141 ], [ %131, %137 ], [ %131, %130 ]
  %149 = phi i64 [ %144, %141 ], [ %131, %137 ], [ %134, %130 ]
  %150 = sub i64 %149, %148
  %151 = tail call i64 @llvm.umin.i64(i64 %132, i64 %150)
  %152 = getelementptr inbounds nuw i8, ptr %147, i64 %148
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef align 1 %152, ptr noundef align 1 %133, i64 noundef %151, i1 noundef false) #10
  %153 = load i64, ptr %123, align 8, !tbaa !27
  %154 = add i64 %153, %151
  store i64 %154, ptr %123, align 8, !tbaa !27
  %155 = getelementptr inbounds nuw i8, ptr %133, i64 %151
  %156 = sub i64 %132, %151
  %157 = icmp eq i64 %156, 0
  br i1 %157, label %.loopexit10.i.i.i, label %130

.loopexit10.i.i.i:                                ; preds = %146, %124
  %158 = phi i64 [ %125, %124 ], [ %154, %146 ]
  %159 = getelementptr inbounds nuw i8, ptr %122, i64 16
  %160 = getelementptr inbounds nuw i8, ptr %122, i64 24
  br label %161

161:                                              ; preds = %182, %.loopexit10.i.i.i
  %162 = phi i64 [ %158, %.loopexit10.i.i.i ], [ %188, %182 ]
  %163 = phi ptr [ @.str.1, %.loopexit10.i.i.i ], [ %189, %182 ]
  %164 = load i64, ptr %122, align 8, !tbaa !28
  %165 = icmp eq i64 %162, %164
  %166 = load ptr, ptr %159, align 8, !tbaa !26
  br i1 %165, label %171, label %.thread.i.i.i

.thread.i.i.i:                                    ; preds = %161
  %167 = getelementptr inbounds nuw i8, ptr %166, i64 %162
  %168 = load i8, ptr %163, align 1
  store i8 %168, ptr %167, align 1
  %169 = load i64, ptr %123, align 8, !tbaa !27
  %170 = add i64 %169, 1
  store i64 %170, ptr %123, align 8, !tbaa !27
  br label %ackermann_main.exit

171:                                              ; preds = %161
  %172 = icmp eq ptr %166, null
  %173 = icmp eq i64 %162, 0
  %174 = or i1 %173, %172
  br i1 %174, label %182, label %175

175:                                              ; preds = %171
  %176 = load i32, ptr %160, align 8, !tbaa !23
  %177 = tail call i64 @"\01_write"(i32 noundef %176, ptr noundef nonnull %166, i64 noundef %162) #10
  store i64 0, ptr %123, align 8, !tbaa !27
  %178 = load i64, ptr %122, align 8, !tbaa !28
  %179 = load ptr, ptr %159, align 8, !tbaa !26
  %180 = icmp ne i64 %178, 0
  %181 = zext i1 %180 to i64
  br label %182

182:                                              ; preds = %175, %171
  %183 = phi ptr [ %179, %175 ], [ %166, %171 ]
  %184 = phi i64 [ 0, %175 ], [ %162, %171 ]
  %185 = phi i64 [ %181, %175 ], [ 0, %171 ]
  %186 = getelementptr inbounds nuw i8, ptr %183, i64 %184
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef align 1 %186, ptr noundef align 1 %163, i64 noundef %185, i1 noundef false) #10
  %187 = load i64, ptr %123, align 8, !tbaa !27
  %188 = add i64 %187, %185
  store i64 %188, ptr %123, align 8, !tbaa !27
  %189 = getelementptr inbounds nuw i8, ptr %163, i64 %185
  %190 = icmp eq i64 %185, 0
  br i1 %190, label %161, label %ackermann_main.exit

ackermann_main.exit:                              ; preds = %182, %.thread.i.i.i
  tail call void @free(ptr noundef nonnull %103)
  %191 = load ptr, ptr @stdout_buffer, align 8, !tbaa !19
  %192 = icmp eq ptr %191, null
  br i1 %192, label %193, label %204

193:                                              ; preds = %ackermann_main.exit
  %194 = tail call dereferenceable_or_null(32) ptr @malloc(i64 noundef 32) #11
  %195 = icmp eq ptr %194, null
  br i1 %195, label %196, label %197

196:                                              ; preds = %193
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

197:                                              ; preds = %193
  store <2 x i64> <i64 8192, i64 0>, ptr %194, align 8, !tbaa !21
  %198 = getelementptr inbounds nuw i8, ptr %194, i64 24
  store i32 1, ptr %198, align 8, !tbaa !23
  %199 = tail call dereferenceable_or_null(8192) ptr @malloc(i64 noundef 8192) #11
  %200 = getelementptr inbounds nuw i8, ptr %194, i64 16
  store ptr %199, ptr %200, align 8, !tbaa !26
  %201 = icmp eq ptr %199, null
  br i1 %201, label %202, label %203

202:                                              ; preds = %197
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

203:                                              ; preds = %197
  store ptr %194, ptr @stdout_buffer, align 8, !tbaa !19
  br label %208

204:                                              ; preds = %ackermann_main.exit
  %205 = getelementptr inbounds nuw i8, ptr %191, i64 16
  %206 = load ptr, ptr %205, align 8, !tbaa !26
  %207 = icmp eq ptr %206, null
  br i1 %207, label %mml_sys_flush.exit, label %208

208:                                              ; preds = %204, %203
  %209 = phi ptr [ %194, %203 ], [ %191, %204 ]
  %210 = phi ptr [ %199, %203 ], [ %206, %204 ]
  %211 = getelementptr inbounds nuw i8, ptr %209, i64 8
  %212 = load i64, ptr %211, align 8, !tbaa !27
  %213 = icmp eq i64 %212, 0
  br i1 %213, label %mml_sys_flush.exit, label %214

214:                                              ; preds = %208
  %215 = getelementptr inbounds nuw i8, ptr %209, i64 24
  %216 = load i32, ptr %215, align 8, !tbaa !23
  %217 = tail call i64 @"\01_write"(i32 noundef %216, ptr noundef nonnull %210, i64 noundef %212) #10
  store i64 0, ptr %211, align 8, !tbaa !27
  br label %mml_sys_flush.exit

mml_sys_flush.exit:                               ; preds = %204, %208, %214
  ret i32 0
}

; Function Attrs: mustprogress nofree nounwind willreturn allockind("alloc,uninitialized") allocsize(0) memory(inaccessiblemem: readwrite, errnomem: write)
declare noalias noundef ptr @malloc(i64 noundef) local_unnamed_addr #2

; Function Attrs: cold noreturn nounwind ssp uwtable(sync)
define internal fastcc void @mml_panic(ptr noundef %0) unnamed_addr #3 {
  %2 = tail call i64 @"\01_write"(i32 noundef 2, ptr noundef nonnull @.str.30, i64 noundef 7) #10
  %3 = tail call i64 @strlen(ptr noundef nonnull dereferenceable(1) %0) #10
  %4 = tail call i64 @"\01_write"(i32 noundef 2, ptr noundef nonnull %0, i64 noundef %3) #10
  %5 = tail call i64 @"\01_write"(i32 noundef 2, ptr noundef nonnull @.str.1, i64 noundef 1) #10
  tail call void @abort() #12
  unreachable
}

declare i64 @"\01_write"(i32 noundef, ptr noundef, i64 noundef) local_unnamed_addr #4

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: read)
declare i64 @strlen(ptr noundef captures(none)) local_unnamed_addr #5

; Function Attrs: cold nofree noreturn nounwind
declare void @abort() local_unnamed_addr #6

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

attributes #0 = { nofree nosync nounwind memory(none) "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #1 = { nounwind "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #2 = { mustprogress nofree nounwind willreturn allockind("alloc,uninitialized") allocsize(0) memory(inaccessiblemem: readwrite, errnomem: write) "alloc-family"="malloc" "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #3 = { cold noreturn nounwind ssp uwtable(sync) "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #4 = { "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #5 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: read) "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #6 = { cold nofree noreturn nounwind "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #7 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #8 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #9 = { mustprogress nounwind willreturn allockind("free") memory(argmem: readwrite, inaccessiblemem: readwrite) "alloc-family"="malloc" "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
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
