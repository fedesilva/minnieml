; ModuleID = 'QuicksortSafe_opt.bc'
source_filename = "llvm-link"
target datalayout = "e-m:o-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-n32:64-S128-Fn32"
target triple = "arm64-apple-macosx26.0.0"

%struct.String = type { i32, ptr }

@str.0 = private unnamed_addr constant [17 x i8] c"Median checksum: ", align 1
@.str.1 = private unnamed_addr constant [2 x i8] c"\0A\00", align 1
@__stderrp = external local_unnamed_addr global ptr, align 8
@.str.30 = private unnamed_addr constant [8 x i8] c"panic: \00", align 1
@.str.31 = private unnamed_addr constant [14 x i8] c"out of memory\00", align 1
@stdout_buffer = internal unnamed_addr global ptr null, align 8
@.str.32 = private unnamed_addr constant [27 x i8] c"length exceeds Int32 range\00", align 1
@.str.33 = private unnamed_addr constant [44 x i8] c"Array index out of bounds: %d (length: %d)\0A\00", align 1

; Function Attrs: nofree nounwind
define internal fastcc void @quicksortsafe_quicksort(%struct.String %0, i32 %1, i32 %2) unnamed_addr #0 {
entry:
  %3 = icmp slt i32 %1, %2
  br i1 %3, label %tailrec.then.7.lr.ph, label %tailrec.else.7

tailrec.then.7.lr.ph:                             ; preds = %entry
  %4 = icmp ult i32 %2, 1000000
  %source.i.i = extractvalue %struct.String %0, 1
  %5 = zext nneg i32 %2 to i64
  %slot.i.i = getelementptr inbounds nuw [4 x i8], ptr %source.i.i, i64 %5
  br i1 %4, label %tailrec.then.7, label %9

tailrec.then.7:                                   ; preds = %tailrec.then.7.lr.ph, %quicksortsafe_partition.exit
  %6 = phi i32 [ %24, %quicksortsafe_partition.exit ], [ %1, %tailrec.then.7.lr.ph ]
  %old.i.i = load i32, ptr %slot.i.i, align 4
  %7 = add i32 %6, -1
  %umax.i = tail call i32 @llvm.umax.i32(i32 %6, i32 1000000)
  %8 = add i32 %umax.i, -1
  br label %tailrec.then.11.lr.ph.i.i

9:                                                ; preds = %tailrec.then.7.lr.ph
  tail call fastcc void @array_index_fail(i32 noundef 1000000, i32 noundef %2) #14
  unreachable

tailrec.then.11.lr.ph.i.i:                        ; preds = %quicksortsafe_swap.exit.i.i, %tailrec.then.7
  %.ph110.i.i = phi i32 [ %7, %tailrec.then.7 ], [ %13, %quicksortsafe_swap.exit.i.i ]
  %.ph9.i.i = phi i32 [ %6, %tailrec.then.7 ], [ %17, %quicksortsafe_swap.exit.i.i ]
  %10 = zext i32 %.ph9.i.i to i64
  %umax.i.i = tail call i32 @llvm.umax.i32(i32 %.ph9.i.i, i32 1000000)
  %wide.trip.count.i.i = zext i32 %umax.i.i to i64
  br label %tailrec.then.11.i.i

tailrec.then.11.i.i:                              ; preds = %tailrec.else.14.i.i, %tailrec.then.11.lr.ph.i.i
  %indvars.iv.i.i = phi i64 [ %10, %tailrec.then.11.lr.ph.i.i ], [ %indvars.iv.next.i.i, %tailrec.else.14.i.i ]
  %exitcond.not.i.i = icmp eq i64 %indvars.iv.i.i, %wide.trip.count.i.i
  br i1 %exitcond.not.i.i, label %11, label %quicksortsafe_array_get__instance_19.exit.i.i

11:                                               ; preds = %tailrec.then.11.i.i
  tail call fastcc void @array_index_fail(i32 noundef 1000000, i32 noundef %umax.i.i) #14
  unreachable

quicksortsafe_array_get__instance_19.exit.i.i:    ; preds = %tailrec.then.11.i.i
  %slot.i.i.i = getelementptr inbounds nuw [4 x i8], ptr %source.i.i, i64 %indvars.iv.i.i
  %old.i.i.i = load i32, ptr %slot.i.i.i, align 4
  %12 = icmp slt i32 %old.i.i.i, %old.i.i
  br i1 %12, label %tailrec.then.14.i.i, label %tailrec.else.14.i.i

tailrec.then.14.i.i:                              ; preds = %quicksortsafe_array_get__instance_19.exit.i.i
  %13 = add i32 %.ph110.i.i, 1
  %exitcond.not.i = icmp eq i32 %.ph110.i.i, %8
  br i1 %exitcond.not.i, label %14, label %quicksortsafe_swap.exit.i.i

14:                                               ; preds = %tailrec.then.14.i.i
  tail call fastcc void @array_index_fail(i32 noundef 1000000, i32 noundef %13) #14
  unreachable

quicksortsafe_swap.exit.i.i:                      ; preds = %tailrec.then.14.i.i
  %slot.i.i.i.le = getelementptr inbounds nuw [4 x i8], ptr %source.i.i, i64 %indvars.iv.i.i
  %15 = trunc nuw i64 %indvars.iv.i.i to i32
  %16 = zext nneg i32 %13 to i64
  %slot.i.i.i.i = getelementptr inbounds nuw [4 x i8], ptr %source.i.i, i64 %16
  %old.i.i.i.i = load i32, ptr %slot.i.i.i.i, align 4
  store i32 %old.i.i.i, ptr %slot.i.i.i.i, align 4
  store i32 %old.i.i.i.i, ptr %slot.i.i.i.le, align 4
  %17 = add nuw nsw i32 %15, 1
  %18 = icmp slt i32 %17, %2
  br i1 %18, label %tailrec.then.11.lr.ph.i.i, label %quicksortsafe_partition_loop.exit.i

tailrec.else.14.i.i:                              ; preds = %quicksortsafe_array_get__instance_19.exit.i.i
  %indvars.iv.next.i.i = add nuw nsw i64 %indvars.iv.i.i, 1
  %19 = icmp samesign ult i64 %indvars.iv.next.i.i, %5
  br i1 %19, label %tailrec.then.11.i.i, label %quicksortsafe_partition_loop.exit.i

quicksortsafe_partition_loop.exit.i:              ; preds = %quicksortsafe_swap.exit.i.i, %tailrec.else.14.i.i
  %.ph1.lcssa5.i.i = phi i32 [ %.ph110.i.i, %tailrec.else.14.i.i ], [ %13, %quicksortsafe_swap.exit.i.i ]
  %20 = add i32 %.ph1.lcssa5.i.i, 1
  %21 = icmp ult i32 %20, 1000000
  br i1 %21, label %quicksortsafe_partition.exit, label %22

22:                                               ; preds = %quicksortsafe_partition_loop.exit.i
  tail call fastcc void @array_index_fail(i32 noundef 1000000, i32 noundef %20) #14
  unreachable

quicksortsafe_partition.exit:                     ; preds = %quicksortsafe_partition_loop.exit.i
  %23 = zext nneg i32 %20 to i64
  %slot.i.i3.i = getelementptr inbounds nuw [4 x i8], ptr %source.i.i, i64 %23
  %old.i.i4.i = load i32, ptr %slot.i.i3.i, align 4
  %old.i3.i.i = load i32, ptr %slot.i.i, align 4
  store i32 %old.i3.i.i, ptr %slot.i.i3.i, align 4
  store i32 %old.i.i4.i, ptr %slot.i.i, align 4
  tail call fastcc void @quicksortsafe_quicksort(%struct.String %0, i32 %6, i32 %.ph1.lcssa5.i.i)
  %24 = add nsw i32 %.ph1.lcssa5.i.i, 2
  %25 = icmp slt i32 %24, %2
  br i1 %25, label %tailrec.then.7, label %tailrec.else.7

tailrec.else.7:                                   ; preds = %quicksortsafe_partition.exit, %entry
  ret void
}

; Function Attrs: nounwind
define noundef i32 @main(i32 %0, ptr nofree readnone captures(none) %1) local_unnamed_addr #1 {
entry:
  %2 = alloca [10 x i8], align 1
  %3 = alloca [12 x i8], align 1
  %calloc.i.i.i = tail call dereferenceable_or_null(4000000) ptr @calloc(i64 1, i64 4000000)
  %4 = icmp eq ptr %calloc.i.i.i, null
  br i1 %4, label %5, label %quicksortsafe_array_set__instance_15.exit.i.i.i

5:                                                ; preds = %entry
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

quicksortsafe_array_set__instance_15.exit.i.i.i:  ; preds = %entry, %quicksortsafe_array_set__instance_15.exit.i.i.i
  %indvars.iv.i.i.i = phi i64 [ %indvars.iv.next.i.i.i, %quicksortsafe_array_set__instance_15.exit.i.i.i ], [ 0, %entry ]
  %6 = phi i32 [ %9, %quicksortsafe_array_set__instance_15.exit.i.i.i ], [ 42, %entry ]
  %7 = mul nuw nsw i32 %6, 25173
  %8 = add nuw nsw i32 %7, 13849
  %9 = and i32 %8, 65535
  %slot.i.i.i.i = getelementptr inbounds nuw [4 x i8], ptr %calloc.i.i.i, i64 %indvars.iv.i.i.i
  store i32 %9, ptr %slot.i.i.i.i, align 4
  %indvars.iv.next.i.i.i = add nuw nsw i64 %indvars.iv.i.i.i, 1
  %exitcond.not.i.i.i = icmp eq i64 %indvars.iv.next.i.i.i, 1000000
  br i1 %exitcond.not.i.i.i, label %quicksortsafe_run_sort.exit.i, label %quicksortsafe_array_set__instance_15.exit.i.i.i

quicksortsafe_run_sort.exit.i:                    ; preds = %quicksortsafe_array_set__instance_15.exit.i.i.i
  %array.i.i.i.i = insertvalue %struct.String { i32 1000000, ptr undef }, ptr %calloc.i.i.i, 1
  tail call fastcc void @quicksortsafe_quicksort(%struct.String %array.i.i.i.i, i32 0, i32 999999)
  %slot.i.i.i = getelementptr inbounds nuw i8, ptr %calloc.i.i.i, i64 2000000
  %old.i.i.i = load i32, ptr %slot.i.i.i, align 4
  tail call void @free(ptr noundef nonnull %calloc.i.i.i)
  call void @llvm.lifetime.start.p0(ptr nonnull %3) #15
  call void @llvm.lifetime.start.p0(ptr nonnull %2) #15
  %10 = icmp slt i32 %old.i.i.i, 0
  br i1 %10, label %11, label %14

11:                                               ; preds = %quicksortsafe_run_sort.exit.i
  %12 = getelementptr inbounds nuw i8, ptr %3, i64 1
  store i8 45, ptr %3, align 1, !tbaa !10
  %13 = sub i32 0, %old.i.i.i
  br label %14

14:                                               ; preds = %11, %quicksortsafe_run_sort.exit.i
  %15 = phi ptr [ %12, %11 ], [ %3, %quicksortsafe_run_sort.exit.i ]
  %16 = phi i64 [ 1, %11 ], [ 0, %quicksortsafe_run_sort.exit.i ]
  %17 = phi i32 [ %13, %11 ], [ %old.i.i.i, %quicksortsafe_run_sort.exit.i ]
  br label %18

18:                                               ; preds = %18, %14
  %19 = phi i32 [ %17, %14 ], [ %21, %18 ]
  %20 = phi i64 [ 0, %14 ], [ %26, %18 ]
  %21 = udiv i32 %19, 10
  %22 = mul i32 %21, 246
  %23 = add i32 %22, %19
  %24 = trunc i32 %23 to i8
  %25 = add i8 %24, 48
  %26 = add i64 %20, 1
  %27 = getelementptr inbounds nuw i8, ptr %2, i64 %20
  store i8 %25, ptr %27, align 1, !tbaa !10
  %28 = icmp ult i32 %19, 10
  br i1 %28, label %29, label %18, !llvm.loop !11

29:                                               ; preds = %18
  %30 = add i64 %26, %16
  %31 = icmp ugt i64 %30, 11
  br i1 %31, label %.loopexit.i.i.i, label %32

32:                                               ; preds = %29
  %33 = icmp eq i64 %26, 0
  br i1 %33, label %.loopexit.i.i.i, label %34

34:                                               ; preds = %32
  %35 = icmp ult i64 %26, 8
  br i1 %35, label %.preheader, label %36

36:                                               ; preds = %34
  %37 = icmp ult i64 %26, 64
  br i1 %37, label %69, label %38

38:                                               ; preds = %36
  %39 = and i64 %26, -64
  br label %40

40:                                               ; preds = %40, %38
  %41 = phi i64 [ 0, %38 ], [ %60, %40 ]
  %42 = sub i64 %20, %41
  %43 = getelementptr inbounds nuw i8, ptr %2, i64 %42
  %44 = getelementptr inbounds i8, ptr %43, i64 -15
  %45 = getelementptr inbounds i8, ptr %43, i64 -31
  %46 = getelementptr inbounds i8, ptr %43, i64 -47
  %47 = getelementptr inbounds i8, ptr %43, i64 -63
  %48 = load <16 x i8>, ptr %44, align 1, !tbaa !10
  %49 = load <16 x i8>, ptr %45, align 1, !tbaa !10
  %50 = load <16 x i8>, ptr %46, align 1, !tbaa !10
  %51 = load <16 x i8>, ptr %47, align 1, !tbaa !10
  %52 = shufflevector <16 x i8> %48, <16 x i8> poison, <16 x i32> <i32 15, i32 14, i32 13, i32 12, i32 11, i32 10, i32 9, i32 8, i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %53 = shufflevector <16 x i8> %49, <16 x i8> poison, <16 x i32> <i32 15, i32 14, i32 13, i32 12, i32 11, i32 10, i32 9, i32 8, i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %54 = shufflevector <16 x i8> %50, <16 x i8> poison, <16 x i32> <i32 15, i32 14, i32 13, i32 12, i32 11, i32 10, i32 9, i32 8, i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %55 = shufflevector <16 x i8> %51, <16 x i8> poison, <16 x i32> <i32 15, i32 14, i32 13, i32 12, i32 11, i32 10, i32 9, i32 8, i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %56 = getelementptr inbounds nuw i8, ptr %15, i64 %41
  %57 = getelementptr inbounds nuw i8, ptr %56, i64 16
  %58 = getelementptr inbounds nuw i8, ptr %56, i64 32
  %59 = getelementptr inbounds nuw i8, ptr %56, i64 48
  store <16 x i8> %52, ptr %56, align 1, !tbaa !10
  store <16 x i8> %53, ptr %57, align 1, !tbaa !10
  store <16 x i8> %54, ptr %58, align 1, !tbaa !10
  store <16 x i8> %55, ptr %59, align 1, !tbaa !10
  %60 = add nuw i64 %41, 64
  %61 = icmp eq i64 %60, %39
  br i1 %61, label %62, label %40, !llvm.loop !13

62:                                               ; preds = %40
  %63 = or disjoint i64 %39, %16
  %64 = icmp eq i64 %26, %39
  br i1 %64, label %.loopexit.i.i.i, label %65

65:                                               ; preds = %62
  %66 = and i64 %26, 63
  %67 = and i64 %26, 56
  %68 = icmp eq i64 %67, 0
  br i1 %68, label %.preheader, label %69, !prof !16

69:                                               ; preds = %65, %36
  %70 = phi i64 [ %39, %65 ], [ 0, %36 ]
  %71 = and i64 %26, -8
  br label %72

72:                                               ; preds = %72, %69
  %73 = phi i64 [ %70, %69 ], [ %80, %72 ]
  %74 = sub i64 %20, %73
  %75 = getelementptr inbounds nuw i8, ptr %2, i64 %74
  %76 = getelementptr inbounds i8, ptr %75, i64 -7
  %77 = load <8 x i8>, ptr %76, align 1, !tbaa !10
  %78 = shufflevector <8 x i8> %77, <8 x i8> poison, <8 x i32> <i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %79 = getelementptr inbounds nuw i8, ptr %15, i64 %73
  store <8 x i8> %78, ptr %79, align 1, !tbaa !10
  %80 = add nuw i64 %73, 8
  %81 = icmp eq i64 %80, %71
  br i1 %81, label %82, label %72, !llvm.loop !17

82:                                               ; preds = %72
  %83 = and i64 %26, 7
  %84 = or disjoint i64 %71, %16
  %85 = icmp eq i64 %26, %71
  br i1 %85, label %.loopexit.i.i.i, label %.preheader

.preheader:                                       ; preds = %82, %65, %34
  %.ph = phi i64 [ %83, %82 ], [ %66, %65 ], [ %26, %34 ]
  %.ph61 = phi i64 [ %84, %82 ], [ %63, %65 ], [ %16, %34 ]
  br label %86

86:                                               ; preds = %.preheader, %86
  %87 = phi i64 [ %89, %86 ], [ %.ph, %.preheader ]
  %88 = phi i64 [ %92, %86 ], [ %.ph61, %.preheader ]
  %89 = add i64 %87, -1
  %90 = getelementptr inbounds nuw i8, ptr %2, i64 %89
  %91 = load i8, ptr %90, align 1, !tbaa !10
  %92 = add i64 %88, 1
  %93 = getelementptr inbounds nuw i8, ptr %3, i64 %88
  store i8 %91, ptr %93, align 1, !tbaa !10
  %94 = icmp eq i64 %89, 0
  br i1 %94, label %.loopexit.i.i.i, label %86, !llvm.loop !18

.loopexit.i.i.i:                                  ; preds = %86, %82, %62, %32, %29
  %95 = phi i64 [ 0, %29 ], [ %16, %32 ], [ %84, %82 ], [ %63, %62 ], [ %92, %86 ]
  call void @llvm.lifetime.end.p0(ptr nonnull %2) #15
  %96 = add i64 %95, 1
  %97 = tail call ptr @malloc(i64 noundef %96) #16
  %98 = icmp eq ptr %97, null
  br i1 %98, label %99, label %100

99:                                               ; preds = %.loopexit.i.i.i
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

100:                                              ; preds = %.loopexit.i.i.i
  call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %97, ptr noundef nonnull align 1 %3, i64 noundef %95, i1 noundef false) #15
  %101 = getelementptr inbounds nuw i8, ptr %97, i64 %95
  store i8 0, ptr %101, align 1, !tbaa !10
  call void @llvm.lifetime.end.p0(ptr nonnull %3) #15
  %sext.i = shl i64 %95, 32
  %102 = ashr exact i64 %sext.i, 32
  %103 = add nsw i64 %102, 17
  %104 = icmp ugt i64 %103, 2147483647
  br i1 %104, label %105, label %106

105:                                              ; preds = %100
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.32)
  unreachable

106:                                              ; preds = %100
  %107 = add nsw i64 %102, 18
  %108 = tail call ptr @malloc(i64 noundef %107) #16
  %109 = icmp eq ptr %108, null
  br i1 %109, label %110, label %quicksortsafe__anon_139.exit.i

110:                                              ; preds = %106
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

quicksortsafe__anon_139.exit.i:                   ; preds = %106
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 dereferenceable(17) %108, ptr noundef nonnull align 1 dereferenceable(17) @str.0, i64 noundef 17, i1 noundef false) #15
  %111 = getelementptr inbounds nuw i8, ptr %108, i64 17
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %111, ptr noundef nonnull align 1 %97, i64 noundef %102, i1 noundef false) #15
  %112 = getelementptr inbounds nuw i8, ptr %108, i64 %103
  store i8 0, ptr %112, align 1, !tbaa !10
  tail call void @free(ptr noundef nonnull %97)
  %113 = load ptr, ptr @stdout_buffer, align 8, !tbaa !19
  %114 = icmp eq ptr %113, null
  br i1 %114, label %115, label %126

115:                                              ; preds = %quicksortsafe__anon_139.exit.i
  %116 = tail call dereferenceable_or_null(32) ptr @malloc(i64 noundef 32) #16
  %117 = icmp eq ptr %116, null
  br i1 %117, label %118, label %119

118:                                              ; preds = %115
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

119:                                              ; preds = %115
  store <2 x i64> <i64 8192, i64 0>, ptr %116, align 8, !tbaa !21
  %120 = getelementptr inbounds nuw i8, ptr %116, i64 24
  store i32 1, ptr %120, align 8, !tbaa !23
  %121 = tail call dereferenceable_or_null(8192) ptr @malloc(i64 noundef 8192) #16
  %122 = getelementptr inbounds nuw i8, ptr %116, i64 16
  store ptr %121, ptr %122, align 8, !tbaa !26
  %123 = icmp eq ptr %121, null
  br i1 %123, label %124, label %125

124:                                              ; preds = %119
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

125:                                              ; preds = %119
  store ptr %116, ptr @stdout_buffer, align 8, !tbaa !19
  br label %126

126:                                              ; preds = %125, %quicksortsafe__anon_139.exit.i
  %127 = phi ptr [ %116, %125 ], [ %113, %quicksortsafe__anon_139.exit.i ]
  %.not.i = icmp eq i64 %103, 0
  %128 = getelementptr inbounds nuw i8, ptr %127, i64 8
  br i1 %.not.i, label %129, label %131

129:                                              ; preds = %126
  %130 = load i64, ptr %128, align 8, !tbaa !27
  br label %.loopexit10.i.i.i

131:                                              ; preds = %126
  %132 = getelementptr inbounds nuw i8, ptr %127, i64 16
  %133 = getelementptr inbounds nuw i8, ptr %127, i64 24
  %134 = load i64, ptr %128, align 8, !tbaa !27
  br label %135

135:                                              ; preds = %151, %131
  %136 = phi i64 [ %159, %151 ], [ %134, %131 ]
  %137 = phi i64 [ %161, %151 ], [ %103, %131 ]
  %138 = phi ptr [ %160, %151 ], [ %108, %131 ]
  %139 = load i64, ptr %127, align 8, !tbaa !28
  %140 = icmp eq i64 %136, %139
  %141 = load ptr, ptr %132, align 8, !tbaa !26
  br i1 %140, label %142, label %151

142:                                              ; preds = %135
  %143 = icmp eq ptr %141, null
  %144 = icmp eq i64 %136, 0
  %145 = or i1 %144, %143
  br i1 %145, label %151, label %146

146:                                              ; preds = %142
  %147 = load i32, ptr %133, align 8, !tbaa !23
  %148 = tail call i64 @"\01_write"(i32 noundef %147, ptr noundef nonnull %141, i64 noundef %136) #15
  store i64 0, ptr %128, align 8, !tbaa !27
  %149 = load i64, ptr %127, align 8, !tbaa !28
  %150 = load ptr, ptr %132, align 8, !tbaa !26
  br label %151

151:                                              ; preds = %146, %142, %135
  %152 = phi ptr [ %150, %146 ], [ %141, %142 ], [ %141, %135 ]
  %153 = phi i64 [ 0, %146 ], [ %136, %142 ], [ %136, %135 ]
  %154 = phi i64 [ %149, %146 ], [ %136, %142 ], [ %139, %135 ]
  %155 = sub i64 %154, %153
  %156 = tail call i64 @llvm.umin.i64(i64 %137, i64 %155)
  %157 = getelementptr inbounds nuw i8, ptr %152, i64 %153
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef align 1 %157, ptr noundef align 1 %138, i64 noundef %156, i1 noundef false) #15
  %158 = load i64, ptr %128, align 8, !tbaa !27
  %159 = add i64 %158, %156
  store i64 %159, ptr %128, align 8, !tbaa !27
  %160 = getelementptr inbounds nuw i8, ptr %138, i64 %156
  %161 = sub i64 %137, %156
  %162 = icmp eq i64 %161, 0
  br i1 %162, label %.loopexit10.i.i.i, label %135

.loopexit10.i.i.i:                                ; preds = %151, %129
  %163 = phi i64 [ %130, %129 ], [ %159, %151 ]
  %164 = getelementptr inbounds nuw i8, ptr %127, i64 16
  %165 = getelementptr inbounds nuw i8, ptr %127, i64 24
  br label %166

166:                                              ; preds = %187, %.loopexit10.i.i.i
  %167 = phi i64 [ %163, %.loopexit10.i.i.i ], [ %193, %187 ]
  %168 = phi ptr [ @.str.1, %.loopexit10.i.i.i ], [ %194, %187 ]
  %169 = load i64, ptr %127, align 8, !tbaa !28
  %170 = icmp eq i64 %167, %169
  %171 = load ptr, ptr %164, align 8, !tbaa !26
  br i1 %170, label %176, label %.thread.i.i.i

.thread.i.i.i:                                    ; preds = %166
  %172 = getelementptr inbounds nuw i8, ptr %171, i64 %167
  %173 = load i8, ptr %168, align 1
  store i8 %173, ptr %172, align 1
  %174 = load i64, ptr %128, align 8, !tbaa !27
  %175 = add i64 %174, 1
  store i64 %175, ptr %128, align 8, !tbaa !27
  br label %quicksortsafe_main.exit

176:                                              ; preds = %166
  %177 = icmp eq ptr %171, null
  %178 = icmp eq i64 %167, 0
  %179 = or i1 %178, %177
  br i1 %179, label %187, label %180

180:                                              ; preds = %176
  %181 = load i32, ptr %165, align 8, !tbaa !23
  %182 = tail call i64 @"\01_write"(i32 noundef %181, ptr noundef nonnull %171, i64 noundef %167) #15
  store i64 0, ptr %128, align 8, !tbaa !27
  %183 = load i64, ptr %127, align 8, !tbaa !28
  %184 = load ptr, ptr %164, align 8, !tbaa !26
  %185 = icmp ne i64 %183, 0
  %186 = zext i1 %185 to i64
  br label %187

187:                                              ; preds = %180, %176
  %188 = phi ptr [ %184, %180 ], [ %171, %176 ]
  %189 = phi i64 [ 0, %180 ], [ %167, %176 ]
  %190 = phi i64 [ %186, %180 ], [ 0, %176 ]
  %191 = getelementptr inbounds nuw i8, ptr %188, i64 %189
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef align 1 %191, ptr noundef align 1 %168, i64 noundef %190, i1 noundef false) #15
  %192 = load i64, ptr %128, align 8, !tbaa !27
  %193 = add i64 %192, %190
  store i64 %193, ptr %128, align 8, !tbaa !27
  %194 = getelementptr inbounds nuw i8, ptr %168, i64 %190
  %195 = icmp eq i64 %190, 0
  br i1 %195, label %166, label %quicksortsafe_main.exit

quicksortsafe_main.exit:                          ; preds = %187, %.thread.i.i.i
  tail call void @free(ptr noundef nonnull %108)
  %196 = load ptr, ptr @stdout_buffer, align 8, !tbaa !19
  %197 = icmp eq ptr %196, null
  br i1 %197, label %198, label %209

198:                                              ; preds = %quicksortsafe_main.exit
  %199 = tail call dereferenceable_or_null(32) ptr @malloc(i64 noundef 32) #16
  %200 = icmp eq ptr %199, null
  br i1 %200, label %201, label %202

201:                                              ; preds = %198
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

202:                                              ; preds = %198
  store <2 x i64> <i64 8192, i64 0>, ptr %199, align 8, !tbaa !21
  %203 = getelementptr inbounds nuw i8, ptr %199, i64 24
  store i32 1, ptr %203, align 8, !tbaa !23
  %204 = tail call dereferenceable_or_null(8192) ptr @malloc(i64 noundef 8192) #16
  %205 = getelementptr inbounds nuw i8, ptr %199, i64 16
  store ptr %204, ptr %205, align 8, !tbaa !26
  %206 = icmp eq ptr %204, null
  br i1 %206, label %207, label %208

207:                                              ; preds = %202
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

208:                                              ; preds = %202
  store ptr %199, ptr @stdout_buffer, align 8, !tbaa !19
  br label %213

209:                                              ; preds = %quicksortsafe_main.exit
  %210 = getelementptr inbounds nuw i8, ptr %196, i64 16
  %211 = load ptr, ptr %210, align 8, !tbaa !26
  %212 = icmp eq ptr %211, null
  br i1 %212, label %mml_sys_flush.exit, label %213

213:                                              ; preds = %209, %208
  %214 = phi ptr [ %199, %208 ], [ %196, %209 ]
  %215 = phi ptr [ %204, %208 ], [ %211, %209 ]
  %216 = getelementptr inbounds nuw i8, ptr %214, i64 8
  %217 = load i64, ptr %216, align 8, !tbaa !27
  %218 = icmp eq i64 %217, 0
  br i1 %218, label %mml_sys_flush.exit, label %219

219:                                              ; preds = %213
  %220 = getelementptr inbounds nuw i8, ptr %214, i64 24
  %221 = load i32, ptr %220, align 8, !tbaa !23
  %222 = tail call i64 @"\01_write"(i32 noundef %221, ptr noundef nonnull %215, i64 noundef %217) #15
  store i64 0, ptr %216, align 8, !tbaa !27
  br label %mml_sys_flush.exit

mml_sys_flush.exit:                               ; preds = %209, %213, %219
  ret i32 0
}

; Function Attrs: mustprogress nofree nounwind willreturn allockind("alloc,uninitialized") allocsize(0) memory(inaccessiblemem: readwrite, errnomem: write)
declare noalias noundef ptr @malloc(i64 noundef) local_unnamed_addr #2

; Function Attrs: cold noreturn nounwind ssp uwtable(sync)
define internal fastcc void @mml_panic(ptr noundef %0) unnamed_addr #3 {
  %2 = tail call i64 @"\01_write"(i32 noundef 2, ptr noundef nonnull @.str.30, i64 noundef 7) #15
  %3 = tail call i64 @strlen(ptr noundef nonnull dereferenceable(1) %0) #15
  %4 = tail call i64 @"\01_write"(i32 noundef 2, ptr noundef nonnull %0, i64 noundef %3) #15
  %5 = tail call i64 @"\01_write"(i32 noundef 2, ptr noundef nonnull @.str.1, i64 noundef 1) #15
  tail call void @abort() #17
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

; Function Attrs: nofree noreturn
declare void @exit(i32 noundef) local_unnamed_addr #10

; Function Attrs: cold nofree noinline noreturn nounwind optsize ssp uwtable(sync)
define internal fastcc void @array_index_fail(i32 noundef %0, i32 noundef range(i32 1000000, 0) %1) unnamed_addr #11 {
  %3 = load ptr, ptr @__stderrp, align 8, !tbaa !29
  %4 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %3, ptr noundef nonnull @.str.33, i32 noundef %1, i32 noundef %0) #15
  %5 = load ptr, ptr @__stderrp, align 8, !tbaa !29
  %6 = tail call i32 @fflush(ptr noundef %5)
  tail call void @exit(i32 noundef 1) #17
  unreachable
}

; Function Attrs: nofree nounwind
declare noundef i32 @fprintf(ptr noundef captures(none), ptr noundef readonly captures(none), ...) local_unnamed_addr #12

; Function Attrs: nofree nounwind
declare noundef i32 @fflush(ptr noundef captures(none)) local_unnamed_addr #12

; Function Attrs: nofree nounwind willreturn allockind("alloc,zeroed") allocsize(0,1) memory(inaccessiblemem: readwrite, errnomem: write)
declare noalias noundef ptr @calloc(i64 noundef, i64 noundef) local_unnamed_addr #13

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.umax.i32(i32, i32) #7

attributes #0 = { nofree nounwind "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #1 = { nounwind "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #2 = { mustprogress nofree nounwind willreturn allockind("alloc,uninitialized") allocsize(0) memory(inaccessiblemem: readwrite, errnomem: write) "alloc-family"="malloc" "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #3 = { cold noreturn nounwind ssp uwtable(sync) "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #4 = { "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #5 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: read) "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #6 = { cold nofree noreturn nounwind "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #7 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #8 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #9 = { mustprogress nounwind willreturn allockind("free") memory(argmem: readwrite, inaccessiblemem: readwrite) "alloc-family"="malloc" "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #10 = { nofree noreturn "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #11 = { cold nofree noinline noreturn nounwind optsize ssp uwtable(sync) "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #12 = { nofree nounwind "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #13 = { nofree nounwind willreturn allockind("alloc,zeroed") allocsize(0,1) memory(inaccessiblemem: readwrite, errnomem: write) "alloc-family"="malloc" }
attributes #14 = { cold noreturn }
attributes #15 = { nounwind }
attributes #16 = { allocsize(0) }
attributes #17 = { cold noreturn nounwind }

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
!29 = !{!30, !30, i64 0}
!30 = !{!"p1 _ZTS7__sFILE", !20, i64 0}
