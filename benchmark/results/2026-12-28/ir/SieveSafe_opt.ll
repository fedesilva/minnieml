; ModuleID = 'SieveSafe_opt.bc'
source_filename = "llvm-link"
target datalayout = "e-m:o-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-n32:64-S128-Fn32"
target triple = "arm64-apple-macosx26.0.0"

%struct.Array = type { i32, ptr }

@str.0 = private constant [43 x i8] c"Usage: sieve [limit between 2 and 10000000]", align 1
@str.1 = private unnamed_addr constant [14 x i8] c"Primes found: ", align 1
@.str.1 = private unnamed_addr constant [2 x i8] c"\0A\00", align 1
@.str.18 = private unnamed_addr constant [25 x i8] c"str_to_int: empty string\00", align 1
@.str.19 = private unnamed_addr constant [33 x i8] c"str_to_int: no digits after sign\00", align 1
@.str.20 = private unnamed_addr constant [32 x i8] c"str_to_int: non-digit character\00", align 1
@.str.21 = private unnamed_addr constant [33 x i8] c"str_to_int: integer out of range\00", align 1
@.str.23 = private unnamed_addr constant [17 x i8] c"division by zero\00", align 1
@__stderrp = external local_unnamed_addr global ptr, align 8
@.str.30 = private unnamed_addr constant [8 x i8] c"panic: \00", align 1
@.str.31 = private unnamed_addr constant [14 x i8] c"out of memory\00", align 1
@stdout_buffer = internal unnamed_addr global ptr null, align 8
@.str.32 = private unnamed_addr constant [27 x i8] c"length exceeds Int32 range\00", align 1
@.str.33 = private unnamed_addr constant [44 x i8] c"Array index out of bounds: %d (length: %d)\0A\00", align 1

; Function Attrs: inlinehint nounwind
define internal fastcc void @sievesafe__anon_149(%struct.Array %0) unnamed_addr #0 {
entry:
  %.fca.0.extract = extractvalue %struct.Array %0, 0
  %.fca.1.extract = extractvalue %struct.Array %0, 1
  %1 = load ptr, ptr @stdout_buffer, align 8, !tbaa !10
  %2 = icmp eq ptr %1, null
  br i1 %2, label %3, label %14

3:                                                ; preds = %entry
  %4 = tail call dereferenceable_or_null(32) ptr @malloc(i64 noundef 32) #14
  %5 = icmp eq ptr %4, null
  br i1 %5, label %6, label %7

6:                                                ; preds = %3
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

7:                                                ; preds = %3
  store <2 x i64> <i64 8192, i64 0>, ptr %4, align 8, !tbaa !12
  %8 = getelementptr inbounds nuw i8, ptr %4, i64 24
  store i32 1, ptr %8, align 8, !tbaa !14
  %9 = tail call dereferenceable_or_null(8192) ptr @malloc(i64 noundef 8192) #14
  %10 = getelementptr inbounds nuw i8, ptr %4, i64 16
  store ptr %9, ptr %10, align 8, !tbaa !17
  %11 = icmp eq ptr %9, null
  br i1 %11, label %12, label %13

12:                                               ; preds = %7
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

13:                                               ; preds = %7
  store ptr %4, ptr @stdout_buffer, align 8, !tbaa !10
  br label %14

14:                                               ; preds = %13, %entry
  %15 = phi ptr [ %4, %13 ], [ %1, %entry ]
  %16 = icmp ne ptr %.fca.1.extract, null
  %17 = icmp ne i32 %.fca.0.extract, 0
  %18 = and i1 %16, %17
  br i1 %18, label %22, label %19

19:                                               ; preds = %14
  %20 = getelementptr inbounds nuw i8, ptr %15, i64 8
  %21 = load i64, ptr %20, align 8, !tbaa !18
  br label %.loopexit10.i

22:                                               ; preds = %14
  %23 = sext i32 %.fca.0.extract to i64
  %24 = getelementptr inbounds nuw i8, ptr %15, i64 8
  %25 = getelementptr inbounds nuw i8, ptr %15, i64 16
  %26 = getelementptr inbounds nuw i8, ptr %15, i64 24
  %27 = load i64, ptr %24, align 8, !tbaa !18
  br label %28

28:                                               ; preds = %44, %22
  %29 = phi i64 [ %52, %44 ], [ %27, %22 ]
  %30 = phi i64 [ %54, %44 ], [ %23, %22 ]
  %31 = phi ptr [ %53, %44 ], [ %.fca.1.extract, %22 ]
  %32 = load i64, ptr %15, align 8, !tbaa !19
  %33 = icmp eq i64 %29, %32
  %34 = load ptr, ptr %25, align 8, !tbaa !17
  br i1 %33, label %35, label %44

35:                                               ; preds = %28
  %36 = icmp eq ptr %34, null
  %37 = icmp eq i64 %29, 0
  %38 = or i1 %37, %36
  br i1 %38, label %44, label %39

39:                                               ; preds = %35
  %40 = load i32, ptr %26, align 8, !tbaa !14
  %41 = tail call i64 @"\01_write"(i32 noundef %40, ptr noundef nonnull %34, i64 noundef %29) #15
  store i64 0, ptr %24, align 8, !tbaa !18
  %42 = load i64, ptr %15, align 8, !tbaa !19
  %43 = load ptr, ptr %25, align 8, !tbaa !17
  br label %44

44:                                               ; preds = %39, %35, %28
  %45 = phi ptr [ %43, %39 ], [ %34, %35 ], [ %34, %28 ]
  %46 = phi i64 [ 0, %39 ], [ %29, %35 ], [ %29, %28 ]
  %47 = phi i64 [ %42, %39 ], [ %29, %35 ], [ %32, %28 ]
  %48 = sub i64 %47, %46
  %49 = tail call i64 @llvm.umin.i64(i64 %30, i64 %48)
  %50 = getelementptr inbounds nuw i8, ptr %45, i64 %46
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef align 1 %50, ptr noundef align 1 %31, i64 noundef %49, i1 noundef false) #15
  %51 = load i64, ptr %24, align 8, !tbaa !18
  %52 = add i64 %51, %49
  store i64 %52, ptr %24, align 8, !tbaa !18
  %53 = getelementptr inbounds nuw i8, ptr %31, i64 %49
  %54 = sub i64 %30, %49
  %55 = icmp eq i64 %54, 0
  br i1 %55, label %.loopexit10.i, label %28

.loopexit10.i:                                    ; preds = %44, %19
  %56 = phi i64 [ %21, %19 ], [ %52, %44 ]
  %57 = getelementptr inbounds nuw i8, ptr %15, i64 8
  %58 = getelementptr inbounds nuw i8, ptr %15, i64 16
  %59 = getelementptr inbounds nuw i8, ptr %15, i64 24
  br label %60

60:                                               ; preds = %81, %.loopexit10.i
  %61 = phi i64 [ %56, %.loopexit10.i ], [ %87, %81 ]
  %62 = phi ptr [ @.str.1, %.loopexit10.i ], [ %88, %81 ]
  %63 = load i64, ptr %15, align 8, !tbaa !19
  %64 = icmp eq i64 %61, %63
  %65 = load ptr, ptr %58, align 8, !tbaa !17
  br i1 %64, label %70, label %.thread.i

.thread.i:                                        ; preds = %60
  %66 = getelementptr inbounds nuw i8, ptr %65, i64 %61
  %67 = load i8, ptr %62, align 1
  store i8 %67, ptr %66, align 1
  %68 = load i64, ptr %57, align 8, !tbaa !18
  %69 = add i64 %68, 1
  store i64 %69, ptr %57, align 8, !tbaa !18
  br label %println.exit

70:                                               ; preds = %60
  %71 = icmp eq ptr %65, null
  %72 = icmp eq i64 %61, 0
  %73 = or i1 %72, %71
  br i1 %73, label %81, label %74

74:                                               ; preds = %70
  %75 = load i32, ptr %59, align 8, !tbaa !14
  %76 = tail call i64 @"\01_write"(i32 noundef %75, ptr noundef nonnull %65, i64 noundef %61) #15
  store i64 0, ptr %57, align 8, !tbaa !18
  %77 = load i64, ptr %15, align 8, !tbaa !19
  %78 = load ptr, ptr %58, align 8, !tbaa !17
  %79 = icmp ne i64 %77, 0
  %80 = zext i1 %79 to i64
  br label %81

81:                                               ; preds = %74, %70
  %82 = phi ptr [ %78, %74 ], [ %65, %70 ]
  %83 = phi i64 [ 0, %74 ], [ %61, %70 ]
  %84 = phi i64 [ %80, %74 ], [ 0, %70 ]
  %85 = getelementptr inbounds nuw i8, ptr %82, i64 %83
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef align 1 %85, ptr noundef align 1 %62, i64 noundef %84, i1 noundef false) #15
  %86 = load i64, ptr %57, align 8, !tbaa !18
  %87 = add i64 %86, %84
  store i64 %87, ptr %57, align 8, !tbaa !18
  %88 = getelementptr inbounds nuw i8, ptr %62, i64 %84
  %89 = icmp eq i64 %84, 0
  br i1 %89, label %60, label %println.exit

println.exit:                                     ; preds = %81, %.thread.i
  ret void
}

; Function Attrs: nounwind
define range(i32 0, 2) i32 @main(i32 %0, ptr nofree readonly captures(none) %1) local_unnamed_addr #1 {
entry:
  %2 = alloca [10 x i8], align 1
  %3 = alloca [12 x i8], align 1
  %4 = tail call i32 @llvm.smax.i32(i32 %0, i32 1)
  %5 = add nsw i32 %4, -1
  %6 = icmp eq i32 %5, 0
  br i1 %6, label %._crit_edge.i.i.thread, label %7

7:                                                ; preds = %entry
  %8 = zext nneg i32 %5 to i64
  %9 = shl nuw nsw i64 %8, 4
  %10 = tail call ptr @malloc(i64 noundef %9) #14
  %11 = icmp eq ptr %10, null
  br i1 %11, label %12, label %._crit_edge.i.i

12:                                               ; preds = %7
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

._crit_edge.i.i:                                  ; preds = %7
  %13 = icmp sgt i32 %0, 1
  br i1 %13, label %.preheader.i.i.preheader, label %sievesafe_array_get__instance_29.exit.i

._crit_edge.i.i.thread:                           ; preds = %entry
  %14 = icmp sgt i32 %0, 1
  br i1 %14, label %.preheader.i.i.preheader, label %.thread.i

.preheader.i.i.preheader:                         ; preds = %._crit_edge.i.i.thread, %._crit_edge.i.i
  %15 = phi ptr [ null, %._crit_edge.i.i.thread ], [ %10, %._crit_edge.i.i ]
  %.pre-phi.i.i66 = phi i64 [ 0, %._crit_edge.i.i.thread ], [ %8, %._crit_edge.i.i ]
  br label %.preheader.i.i

.preheader.i.i:                                   ; preds = %.preheader.i.i.preheader, %34
  %16 = phi i64 [ %17, %34 ], [ 0, %.preheader.i.i.preheader ]
  %17 = add nuw nsw i64 %16, 1
  %18 = getelementptr inbounds nuw [8 x i8], ptr %1, i64 %17
  %19 = load ptr, ptr %18, align 8, !tbaa !20
  %20 = tail call i64 @strlen(ptr noundef nonnull dereferenceable(1) %19) #15
  %21 = icmp ugt i64 %20, 2147483647
  br i1 %21, label %22, label %23

22:                                               ; preds = %.preheader.i.i
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.32)
  unreachable

23:                                               ; preds = %.preheader.i.i
  %24 = getelementptr inbounds nuw [16 x i8], ptr %15, i64 %16
  %25 = icmp eq i64 %20, 0
  br i1 %25, label %34, label %26

26:                                               ; preds = %23
  %27 = add nuw nsw i64 %20, 1
  %28 = tail call ptr @malloc(i64 noundef %27) #14
  %29 = icmp eq ptr %28, null
  br i1 %29, label %30, label %31

30:                                               ; preds = %26
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

31:                                               ; preds = %26
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %28, ptr noundef nonnull align 1 %19, i64 noundef %20, i1 noundef false) #15
  %32 = getelementptr inbounds nuw i8, ptr %28, i64 %20
  store i8 0, ptr %32, align 1, !tbaa !21
  %33 = ptrtoint ptr %28 to i64
  br label %34

34:                                               ; preds = %31, %23
  %35 = phi i64 [ %33, %31 ], [ 0, %23 ]
  store i64 %20, ptr %24, align 8
  %36 = getelementptr inbounds nuw i8, ptr %24, i64 8
  store i64 %35, ptr %36, align 8, !tbaa !20
  %37 = icmp eq i64 %17, %.pre-phi.i.i66
  br i1 %37, label %sievesafe_array_get__instance_29.exit.i, label %.preheader.i.i, !llvm.loop !22

sievesafe_array_get__instance_29.exit.i:          ; preds = %34, %._crit_edge.i.i
  %38 = phi ptr [ %10, %._crit_edge.i.i ], [ %15, %34 ]
  %.pre-phi.i.i68 = phi i64 [ %8, %._crit_edge.i.i ], [ %.pre-phi.i.i66, %34 ]
  %old.i.i = load %struct.Array, ptr %38, align 8
  %.fca.0.extract.i.i = extractvalue %struct.Array %old.i.i, 0
  %.fca.1.extract.i.i = extractvalue %struct.Array %old.i.i, 1
  %.sroa.0.0.insert.ext.i.i = zext i32 %.fca.0.extract.i.i to i64
  %39 = icmp eq ptr %.fca.1.extract.i.i, null
  %40 = icmp eq i32 %.fca.0.extract.i.i, 0
  %41 = select i1 %39, i1 true, i1 %40
  br i1 %41, label %42, label %43

42:                                               ; preds = %sievesafe_array_get__instance_29.exit.i
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.18)
  unreachable

43:                                               ; preds = %sievesafe_array_get__instance_29.exit.i
  %44 = load i8, ptr %.fca.1.extract.i.i, align 1, !tbaa !21
  switch i8 %44, label %48 [
    i8 45, label %45
    i8 43, label %45
  ]

45:                                               ; preds = %43, %43
  %46 = icmp eq i8 %44, 45
  %47 = select i1 %46, i32 -1, i32 1
  br label %48

48:                                               ; preds = %45, %43
  %49 = phi i32 [ %47, %45 ], [ 1, %43 ]
  %50 = phi i32 [ 1, %45 ], [ 0, %43 ]
  %51 = icmp slt i32 %50, %.fca.0.extract.i.i
  br i1 %51, label %53, label %52

52:                                               ; preds = %48
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.19)
  unreachable

53:                                               ; preds = %48
  %54 = icmp slt i32 %49, 0
  %55 = select i1 %54, i64 2147483648, i64 2147483647
  %56 = zext nneg i32 %50 to i64
  br label %57

57:                                               ; preds = %74, %53
  %58 = phi i64 [ %56, %53 ], [ %77, %74 ]
  %59 = phi i64 [ 0, %53 ], [ %.fr93.i, %74 ]
  %60 = getelementptr inbounds nuw i8, ptr %.fca.1.extract.i.i, i64 %58
  %61 = load i8, ptr %60, align 1, !tbaa !21
  %62 = add i8 %61, -58
  %63 = icmp ult i8 %62, -10
  br i1 %63, label %64, label %65

64:                                               ; preds = %57
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.20)
  unreachable

65:                                               ; preds = %57
  %66 = add nsw i8 %61, -48
  %67 = zext nneg i8 %66 to i64
  %68 = sub nuw nsw i64 %55, %67
  %69 = trunc nuw i64 %68 to i32
  %70 = udiv i32 %69, 10
  %71 = zext nneg i32 %70 to i64
  %72 = icmp sgt i64 %59, %71
  br i1 %72, label %73, label %74

73:                                               ; preds = %65
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.21)
  unreachable

74:                                               ; preds = %65
  %75 = mul nsw i64 %59, 10
  %76 = add nsw i64 %75, %67
  %.fr93.i = freeze i64 %76
  %77 = add nuw nsw i64 %58, 1
  %78 = icmp eq i64 %77, %.sroa.0.0.insert.ext.i.i
  br i1 %78, label %merge5.i, label %57, !llvm.loop !24

merge5.i:                                         ; preds = %74
  %.not.i = icmp eq i64 %.pre-phi.i.i68, 1
  br i1 %.not.i, label %sievesafe_op.or.2.exit.i, label %then20.i

sievesafe_op.or.2.exit.i:                         ; preds = %merge5.i
  %79 = trunc i64 %.fr93.i to i32
  %80 = mul i32 %49, %79
  %81 = add i32 %80, -10000001
  %or.cond.i = icmp ult i32 %81, -9999999
  br i1 %or.cond.i, label %then20.i, label %else21.i

then20.i:                                         ; preds = %sievesafe_op.or.2.exit.i, %merge5.i
  tail call fastcc void @sievesafe__anon_149(%struct.Array { i32 43, ptr @str.0 })
  br label %sievesafe_main.exit

else21.i:                                         ; preds = %sievesafe_op.or.2.exit.i
  %82 = add nuw nsw i32 %80, 1
  %83 = lshr i32 %82, 1
  br label %.thread.i

.thread.i:                                        ; preds = %._crit_edge.i.i.thread, %else21.i
  %84 = phi ptr [ %38, %else21.i ], [ null, %._crit_edge.i.i.thread ]
  %.pre-phi.i.i70 = phi i64 [ 1, %else21.i ], [ 0, %._crit_edge.i.i.thread ]
  %.not64 = phi i1 [ false, %else21.i ], [ true, %._crit_edge.i.i.thread ]
  %.fr3.i.i86889092.i = phi i32 [ %80, %else21.i ], [ 10000000, %._crit_edge.i.i.thread ]
  %85 = phi i32 [ %83, %else21.i ], [ 5000000, %._crit_edge.i.i.thread ]
  %86 = zext nneg i32 %85 to i64
  %87 = shl nuw nsw i64 %86, 2
  %calloc.i.i.i = tail call ptr @calloc(i64 1, i64 %87)
  %88 = icmp eq ptr %calloc.i.i.i, null
  br i1 %88, label %99, label %tailrec.then.7.i.i.i.preheader

tailrec.then.7.i.i.i.preheader:                   ; preds = %.thread.i
  %89 = add nsw i64 %86, -1
  %90 = tail call i64 @llvm.umin.i64(i64 %89, i64 %86)
  %min.iters.check = icmp samesign ult i64 %90, 16
  br i1 %min.iters.check, label %tailrec.then.7.i.i.i.preheader152, label %vector.ph

tailrec.then.7.i.i.i.preheader152:                ; preds = %vector.body, %tailrec.then.7.i.i.i.preheader
  %indvars.iv.i.i.i.ph = phi i64 [ 0, %tailrec.then.7.i.i.i.preheader ], [ %n.vec, %vector.body ]
  br label %tailrec.then.7.i.i.i

vector.ph:                                        ; preds = %tailrec.then.7.i.i.i.preheader
  %91 = add nuw nsw i64 %90, 1
  %n.mod.vf = and i64 %91, 15
  %92 = icmp eq i64 %n.mod.vf, 0
  %93 = select i1 %92, i64 16, i64 %n.mod.vf
  %n.vec = sub nsw i64 %91, %93
  br label %vector.body

vector.body:                                      ; preds = %vector.body, %vector.ph
  %index = phi i64 [ 0, %vector.ph ], [ %index.next, %vector.body ]
  %94 = getelementptr inbounds nuw [4 x i8], ptr %calloc.i.i.i, i64 %index
  %95 = getelementptr inbounds nuw i8, ptr %94, i64 16
  %96 = getelementptr inbounds nuw i8, ptr %94, i64 32
  %97 = getelementptr inbounds nuw i8, ptr %94, i64 48
  store <4 x i32> splat (i32 1), ptr %94, align 4
  store <4 x i32> splat (i32 1), ptr %95, align 4
  store <4 x i32> splat (i32 1), ptr %96, align 4
  store <4 x i32> splat (i32 1), ptr %97, align 4
  %index.next = add nuw i64 %index, 16
  %98 = icmp eq i64 %index.next, %n.vec
  br i1 %98, label %tailrec.then.7.i.i.i.preheader152, label %vector.body, !llvm.loop !25

99:                                               ; preds = %.thread.i
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

tailrec.then.7.i.i.i:                             ; preds = %tailrec.then.7.i.i.i.preheader152, %sievesafe_array_set__instance_15.exit.i.i.i
  %indvars.iv.i.i.i = phi i64 [ %indvars.iv.next.i.i.i, %sievesafe_array_set__instance_15.exit.i.i.i ], [ %indvars.iv.i.i.i.ph, %tailrec.then.7.i.i.i.preheader152 ]
  %exitcond.not.i.i.i = icmp eq i64 %indvars.iv.i.i.i, %86
  br i1 %exitcond.not.i.i.i, label %100, label %sievesafe_array_set__instance_15.exit.i.i.i

100:                                              ; preds = %tailrec.then.7.i.i.i
  tail call fastcc void @array_index_fail(i32 noundef %85, i32 noundef %85) #16
  unreachable

sievesafe_array_set__instance_15.exit.i.i.i:      ; preds = %tailrec.then.7.i.i.i
  %slot.i.i.i.i = getelementptr inbounds nuw [4 x i8], ptr %calloc.i.i.i, i64 %indvars.iv.i.i.i
  store i32 1, ptr %slot.i.i.i.i, align 4
  %indvars.iv.next.i.i.i = add nuw nsw i64 %indvars.iv.i.i.i, 1
  %exitcond5.not.i.i.i = icmp eq i64 %indvars.iv.next.i.i.i, %86
  br i1 %exitcond5.not.i.i.i, label %sievesafe_array_set__instance_15.exit.i.i, label %tailrec.then.7.i.i.i, !llvm.loop !28

sievesafe_array_set__instance_15.exit.i.i:        ; preds = %sievesafe_array_set__instance_15.exit.i.i.i
  store i32 0, ptr %calloc.i.i.i, align 4
  %101 = lshr i32 %.fr3.i.i86889092.i, 1
  br label %loop.header.us.i.i.i

loop.header.us.i.i.i:                             ; preds = %__mml_int_divide.exit.us.i.i.i, %sievesafe_array_set__instance_15.exit.i.i
  %102 = phi i32 [ %106, %__mml_int_divide.exit.us.i.i.i ], [ %101, %sievesafe_array_set__instance_15.exit.i.i ]
  %103 = icmp eq i32 %102, 0
  br i1 %103, label %.split.us.i.i.i, label %__mml_int_divide.exit.us.i.i.i

__mml_int_divide.exit.us.i.i.i:                   ; preds = %loop.header.us.i.i.i
  %104 = sdiv i32 %.fr3.i.i86889092.i, %102
  %105 = add i32 %104, %102
  %106 = sdiv i32 %105, 2
  %107 = icmp slt i32 %106, %102
  br i1 %107, label %loop.header.us.i.i.i, label %sievesafe_isqrt.exit.i.i

.split.us.i.i.i:                                  ; preds = %loop.header.us.i.i.i
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.23)
  unreachable

sievesafe_isqrt.exit.i.i:                         ; preds = %__mml_int_divide.exit.us.i.i.i
  %.not17.i.i.i = icmp slt i32 %102, 3
  br i1 %.not17.i.i.i, label %iter.check, label %tailrec.then.9.lr.ph.i.i.i

tailrec.then.9.lr.ph.i.i.i:                       ; preds = %sievesafe_isqrt.exit.i.i
  %108 = lshr i32 %102, 1
  br label %tailrec.then.9.i.i.i

tailrec.then.9.i.i.i:                             ; preds = %sievesafe_clear_multiples.exit.i.i.i, %tailrec.then.9.lr.ph.i.i.i
  %109 = phi i32 [ 3, %tailrec.then.9.lr.ph.i.i.i ], [ %128, %sievesafe_clear_multiples.exit.i.i.i ]
  %110 = sdiv i32 %109, 2
  %111 = icmp sgt i32 %110, %108
  br i1 %111, label %iter.check, label %tailrec.else.7.lr.ph.i.i.i.i

tailrec.else.7.lr.ph.i.i.i.i:                     ; preds = %tailrec.then.9.i.i.i
  %umax.i.i.i.i = tail call i32 @llvm.umax.i32(i32 %85, i32 %110)
  %exitcond.not.i.i.i.i100.not = icmp ult i32 %110, %85
  br i1 %exitcond.not.i.i.i.i100.not, label %sievesafe_array_get__instance_19.exit.i.i.i.i, label %tailrec.else.7.lr.ph.i.i.i.i._crit_edge

tailrec.else.7.i.i.i.i:                           ; preds = %tailrec.else.10.i.i.i.i
  %exitcond.not.i.i.i.i = icmp eq i32 %115, %umax.i.i.i.i
  br i1 %exitcond.not.i.i.i.i, label %tailrec.else.7.lr.ph.i.i.i.i._crit_edge, label %sievesafe_array_get__instance_19.exit.i.i.i.i

tailrec.else.7.lr.ph.i.i.i.i._crit_edge:          ; preds = %tailrec.else.7.lr.ph.i.i.i.i, %tailrec.else.7.i.i.i.i
  tail call fastcc void @array_index_fail(i32 noundef %85, i32 noundef %umax.i.i.i.i) #16
  unreachable

sievesafe_array_get__instance_19.exit.i.i.i.i:    ; preds = %tailrec.else.7.lr.ph.i.i.i.i, %tailrec.else.7.i.i.i.i
  %112 = phi i32 [ %115, %tailrec.else.7.i.i.i.i ], [ %110, %tailrec.else.7.lr.ph.i.i.i.i ]
  %113 = sext i32 %112 to i64
  %slot.i.i.i.i.i = getelementptr inbounds [4 x i8], ptr %calloc.i.i.i, i64 %113
  %old.i.i.i.i.i = load i32, ptr %slot.i.i.i.i.i, align 4
  %114 = icmp eq i32 %old.i.i.i.i.i, 1
  br i1 %114, label %sievesafe_find_next_prime.exit.i.i.i, label %tailrec.else.10.i.i.i.i

tailrec.else.10.i.i.i.i:                          ; preds = %sievesafe_array_get__instance_19.exit.i.i.i.i
  %115 = add i32 %112, 1
  %116 = icmp sgt i32 %115, %108
  br i1 %116, label %iter.check, label %tailrec.else.7.i.i.i.i

sievesafe_find_next_prime.exit.i.i.i:             ; preds = %sievesafe_array_get__instance_19.exit.i.i.i.i
  %.not3.i.i.i = icmp eq i32 %112, 0
  br i1 %.not3.i.i.i, label %iter.check, label %tailrec.then.14.i.i.i

tailrec.then.14.i.i.i:                            ; preds = %sievesafe_find_next_prime.exit.i.i.i
  %117 = shl i32 %112, 1
  %118 = or disjoint i32 %117, 1
  %119 = mul i32 %118, %118
  %120 = sdiv i32 %119, 2
  %121 = icmp slt i32 %120, %85
  br i1 %121, label %tailrec.then.9.i.i.i.i, label %sievesafe_clear_multiples.exit.i.i.i

tailrec.then.9.i.i.i.i:                           ; preds = %tailrec.then.14.i.i.i, %sievesafe_array_set__instance_15.exit.i.i.i.i
  %122 = phi i32 [ %126, %sievesafe_array_set__instance_15.exit.i.i.i.i ], [ %120, %tailrec.then.14.i.i.i ]
  %123 = icmp ult i32 %122, %85
  br i1 %123, label %sievesafe_array_set__instance_15.exit.i.i.i.i, label %124

124:                                              ; preds = %tailrec.then.9.i.i.i.i
  tail call fastcc void @array_index_fail(i32 noundef %85, i32 noundef %122) #16
  unreachable

sievesafe_array_set__instance_15.exit.i.i.i.i:    ; preds = %tailrec.then.9.i.i.i.i
  %125 = zext nneg i32 %122 to i64
  %slot.i.i6.i.i.i = getelementptr inbounds nuw [4 x i8], ptr %calloc.i.i.i, i64 %125
  store i32 0, ptr %slot.i.i6.i.i.i, align 4
  %126 = add i32 %122, %118
  %127 = icmp slt i32 %126, %85
  br i1 %127, label %tailrec.then.9.i.i.i.i, label %sievesafe_clear_multiples.exit.i.i.i

sievesafe_clear_multiples.exit.i.i.i:             ; preds = %sievesafe_array_set__instance_15.exit.i.i.i.i, %tailrec.then.14.i.i.i
  %128 = add i32 %117, 3
  %.not.i.i.i = icmp sgt i32 %128, %102
  br i1 %.not.i.i.i, label %iter.check, label %tailrec.then.9.i.i.i

iter.check:                                       ; preds = %sievesafe_clear_multiples.exit.i.i.i, %sievesafe_find_next_prime.exit.i.i.i, %tailrec.then.9.i.i.i, %tailrec.else.10.i.i.i.i, %sievesafe_isqrt.exit.i.i
  %min.iters.check103 = icmp samesign ult i32 %85, 4
  br i1 %min.iters.check103, label %tailrec.then.9.i.i2.i.i.preheader, label %vector.main.loop.iter.check

vector.main.loop.iter.check:                      ; preds = %iter.check
  %min.iters.check104 = icmp samesign ult i32 %85, 16
  br i1 %min.iters.check104, label %vec.epilog.ph, label %vector.ph105

vector.ph105:                                     ; preds = %vector.main.loop.iter.check
  %n.mod.vf106 = and i64 %86, 12
  %n.vec107 = and i64 %86, 2147483632
  br label %vector.body108

vector.body108:                                   ; preds = %vector.body108, %vector.ph105
  %index109 = phi i64 [ 0, %vector.ph105 ], [ %index.next116, %vector.body108 ]
  %vec.phi = phi <4 x i32> [ <i32 1, i32 0, i32 0, i32 0>, %vector.ph105 ], [ %133, %vector.body108 ]
  %vec.phi110 = phi <4 x i32> [ zeroinitializer, %vector.ph105 ], [ %134, %vector.body108 ]
  %vec.phi111 = phi <4 x i32> [ zeroinitializer, %vector.ph105 ], [ %135, %vector.body108 ]
  %vec.phi112 = phi <4 x i32> [ zeroinitializer, %vector.ph105 ], [ %136, %vector.body108 ]
  %129 = getelementptr inbounds nuw [4 x i8], ptr %calloc.i.i.i, i64 %index109
  %130 = getelementptr inbounds nuw i8, ptr %129, i64 16
  %131 = getelementptr inbounds nuw i8, ptr %129, i64 32
  %132 = getelementptr inbounds nuw i8, ptr %129, i64 48
  %wide.load = load <4 x i32>, ptr %129, align 4
  %wide.load113 = load <4 x i32>, ptr %130, align 4
  %wide.load114 = load <4 x i32>, ptr %131, align 4
  %wide.load115 = load <4 x i32>, ptr %132, align 4
  %133 = add <4 x i32> %wide.load, %vec.phi
  %134 = add <4 x i32> %wide.load113, %vec.phi110
  %135 = add <4 x i32> %wide.load114, %vec.phi111
  %136 = add <4 x i32> %wide.load115, %vec.phi112
  %index.next116 = add nuw i64 %index109, 16
  %137 = icmp eq i64 %index.next116, %n.vec107
  br i1 %137, label %middle.block117, label %vector.body108, !llvm.loop !29

middle.block117:                                  ; preds = %vector.body108
  %bin.rdx = add <4 x i32> %134, %133
  %bin.rdx118 = add <4 x i32> %135, %bin.rdx
  %bin.rdx119 = add <4 x i32> %136, %bin.rdx118
  %138 = tail call i32 @llvm.vector.reduce.add.v4i32(<4 x i32> %bin.rdx119)
  %cmp.n = icmp eq i64 %n.vec107, %86
  br i1 %cmp.n, label %sievesafe_run_sieve.exit.i, label %vec.epilog.iter.check

vec.epilog.iter.check:                            ; preds = %middle.block117
  %min.epilog.iters.check = icmp eq i64 %n.mod.vf106, 0
  br i1 %min.epilog.iters.check, label %tailrec.then.9.i.i2.i.i.preheader, label %vec.epilog.ph, !prof !30

vec.epilog.ph:                                    ; preds = %vector.main.loop.iter.check, %vec.epilog.iter.check
  %vec.epilog.resume.val = phi i64 [ %n.vec107, %vec.epilog.iter.check ], [ 0, %vector.main.loop.iter.check ]
  %bc.merge.rdx = phi i32 [ %138, %vec.epilog.iter.check ], [ 1, %vector.main.loop.iter.check ]
  %n.vec121 = and i64 %86, 2147483644
  %139 = insertelement <4 x i32> <i32 poison, i32 0, i32 0, i32 0>, i32 %bc.merge.rdx, i64 0
  br label %vec.epilog.vector.body

vec.epilog.vector.body:                           ; preds = %vec.epilog.vector.body, %vec.epilog.ph
  %index122 = phi i64 [ %vec.epilog.resume.val, %vec.epilog.ph ], [ %index.next125, %vec.epilog.vector.body ]
  %vec.phi123 = phi <4 x i32> [ %139, %vec.epilog.ph ], [ %141, %vec.epilog.vector.body ]
  %140 = getelementptr inbounds nuw [4 x i8], ptr %calloc.i.i.i, i64 %index122
  %wide.load124 = load <4 x i32>, ptr %140, align 4
  %141 = add <4 x i32> %wide.load124, %vec.phi123
  %index.next125 = add nuw i64 %index122, 4
  %142 = icmp eq i64 %index.next125, %n.vec121
  br i1 %142, label %vec.epilog.middle.block, label %vec.epilog.vector.body, !llvm.loop !31

vec.epilog.middle.block:                          ; preds = %vec.epilog.vector.body
  %143 = tail call i32 @llvm.vector.reduce.add.v4i32(<4 x i32> %141)
  %cmp.n126 = icmp eq i64 %n.vec121, %86
  br i1 %cmp.n126, label %sievesafe_run_sieve.exit.i, label %tailrec.then.9.i.i2.i.i.preheader

tailrec.then.9.i.i2.i.i.preheader:                ; preds = %iter.check, %vec.epilog.iter.check, %vec.epilog.middle.block
  %indvars.iv.i.i.i.i.ph = phi i64 [ 0, %iter.check ], [ %n.vec107, %vec.epilog.iter.check ], [ %n.vec121, %vec.epilog.middle.block ]
  %.ph132 = phi i32 [ 1, %iter.check ], [ %138, %vec.epilog.iter.check ], [ %143, %vec.epilog.middle.block ]
  br label %tailrec.then.9.i.i2.i.i

tailrec.then.9.i.i2.i.i:                          ; preds = %tailrec.then.9.i.i2.i.i.preheader, %tailrec.then.9.i.i2.i.i
  %indvars.iv.i.i.i.i = phi i64 [ %indvars.iv.next.i.i.i.i, %tailrec.then.9.i.i2.i.i ], [ %indvars.iv.i.i.i.i.ph, %tailrec.then.9.i.i2.i.i.preheader ]
  %144 = phi i32 [ %145, %tailrec.then.9.i.i2.i.i ], [ %.ph132, %tailrec.then.9.i.i2.i.i.preheader ]
  %slot.i.i.i3.i.i = getelementptr inbounds nuw [4 x i8], ptr %calloc.i.i.i, i64 %indvars.iv.i.i.i.i
  %old.i.i.i4.i.i = load i32, ptr %slot.i.i.i3.i.i, align 4
  %indvars.iv.next.i.i.i.i = add nuw nsw i64 %indvars.iv.i.i.i.i, 1
  %145 = add i32 %old.i.i.i4.i.i, %144
  %exitcond9.not.i.i.i.i = icmp eq i64 %indvars.iv.next.i.i.i.i, %86
  br i1 %exitcond9.not.i.i.i.i, label %sievesafe_run_sieve.exit.i, label %tailrec.then.9.i.i2.i.i, !llvm.loop !32

sievesafe_run_sieve.exit.i:                       ; preds = %tailrec.then.9.i.i2.i.i, %vec.epilog.middle.block, %middle.block117
  %.lcssa90 = phi i32 [ %143, %vec.epilog.middle.block ], [ %138, %middle.block117 ], [ %145, %tailrec.then.9.i.i2.i.i ]
  tail call void @free(ptr noundef nonnull %calloc.i.i.i)
  call void @llvm.lifetime.start.p0(ptr nonnull %3) #15
  call void @llvm.lifetime.start.p0(ptr nonnull %2) #15
  %146 = icmp slt i32 %.lcssa90, 0
  br i1 %146, label %147, label %150

147:                                              ; preds = %sievesafe_run_sieve.exit.i
  %148 = getelementptr inbounds nuw i8, ptr %3, i64 1
  store i8 45, ptr %3, align 1, !tbaa !21
  %149 = sub i32 0, %.lcssa90
  br label %150

150:                                              ; preds = %147, %sievesafe_run_sieve.exit.i
  %151 = phi ptr [ %148, %147 ], [ %3, %sievesafe_run_sieve.exit.i ]
  %152 = phi i64 [ 1, %147 ], [ 0, %sievesafe_run_sieve.exit.i ]
  %153 = phi i32 [ %149, %147 ], [ %.lcssa90, %sievesafe_run_sieve.exit.i ]
  br label %154

154:                                              ; preds = %154, %150
  %155 = phi i32 [ %153, %150 ], [ %157, %154 ]
  %156 = phi i64 [ 0, %150 ], [ %162, %154 ]
  %157 = udiv i32 %155, 10
  %158 = mul i32 %157, 246
  %159 = add i32 %158, %155
  %160 = trunc i32 %159 to i8
  %161 = add i8 %160, 48
  %162 = add i64 %156, 1
  %163 = getelementptr inbounds nuw i8, ptr %2, i64 %156
  store i8 %161, ptr %163, align 1, !tbaa !21
  %164 = icmp ult i32 %155, 10
  br i1 %164, label %165, label %154, !llvm.loop !33

165:                                              ; preds = %154
  %166 = add i64 %162, %152
  %167 = icmp ugt i64 %166, 11
  br i1 %167, label %.loopexit.i.i.i, label %168

168:                                              ; preds = %165
  %169 = icmp eq i64 %162, 0
  br i1 %169, label %.loopexit.i.i.i, label %170

170:                                              ; preds = %168
  %171 = icmp ult i64 %162, 8
  br i1 %171, label %.preheader, label %172

172:                                              ; preds = %170
  %173 = icmp ult i64 %162, 64
  br i1 %173, label %205, label %174

174:                                              ; preds = %172
  %175 = and i64 %162, -64
  br label %176

176:                                              ; preds = %176, %174
  %177 = phi i64 [ 0, %174 ], [ %196, %176 ]
  %178 = sub i64 %156, %177
  %179 = getelementptr inbounds nuw i8, ptr %2, i64 %178
  %180 = getelementptr inbounds i8, ptr %179, i64 -15
  %181 = getelementptr inbounds i8, ptr %179, i64 -31
  %182 = getelementptr inbounds i8, ptr %179, i64 -47
  %183 = getelementptr inbounds i8, ptr %179, i64 -63
  %184 = load <16 x i8>, ptr %180, align 1, !tbaa !21
  %185 = load <16 x i8>, ptr %181, align 1, !tbaa !21
  %186 = load <16 x i8>, ptr %182, align 1, !tbaa !21
  %187 = load <16 x i8>, ptr %183, align 1, !tbaa !21
  %188 = shufflevector <16 x i8> %184, <16 x i8> poison, <16 x i32> <i32 15, i32 14, i32 13, i32 12, i32 11, i32 10, i32 9, i32 8, i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %189 = shufflevector <16 x i8> %185, <16 x i8> poison, <16 x i32> <i32 15, i32 14, i32 13, i32 12, i32 11, i32 10, i32 9, i32 8, i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %190 = shufflevector <16 x i8> %186, <16 x i8> poison, <16 x i32> <i32 15, i32 14, i32 13, i32 12, i32 11, i32 10, i32 9, i32 8, i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %191 = shufflevector <16 x i8> %187, <16 x i8> poison, <16 x i32> <i32 15, i32 14, i32 13, i32 12, i32 11, i32 10, i32 9, i32 8, i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %192 = getelementptr inbounds nuw i8, ptr %151, i64 %177
  %193 = getelementptr inbounds nuw i8, ptr %192, i64 16
  %194 = getelementptr inbounds nuw i8, ptr %192, i64 32
  %195 = getelementptr inbounds nuw i8, ptr %192, i64 48
  store <16 x i8> %188, ptr %192, align 1, !tbaa !21
  store <16 x i8> %189, ptr %193, align 1, !tbaa !21
  store <16 x i8> %190, ptr %194, align 1, !tbaa !21
  store <16 x i8> %191, ptr %195, align 1, !tbaa !21
  %196 = add nuw i64 %177, 64
  %197 = icmp eq i64 %196, %175
  br i1 %197, label %198, label %176, !llvm.loop !34

198:                                              ; preds = %176
  %199 = or disjoint i64 %175, %152
  %200 = icmp eq i64 %162, %175
  br i1 %200, label %.loopexit.i.i.i, label %201

201:                                              ; preds = %198
  %202 = and i64 %162, 63
  %203 = and i64 %162, 56
  %204 = icmp eq i64 %203, 0
  br i1 %204, label %.preheader, label %205, !prof !35

205:                                              ; preds = %201, %172
  %206 = phi i64 [ %175, %201 ], [ 0, %172 ]
  %207 = and i64 %162, -8
  br label %208

208:                                              ; preds = %208, %205
  %209 = phi i64 [ %206, %205 ], [ %216, %208 ]
  %210 = sub i64 %156, %209
  %211 = getelementptr inbounds nuw i8, ptr %2, i64 %210
  %212 = getelementptr inbounds i8, ptr %211, i64 -7
  %213 = load <8 x i8>, ptr %212, align 1, !tbaa !21
  %214 = shufflevector <8 x i8> %213, <8 x i8> poison, <8 x i32> <i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %215 = getelementptr inbounds nuw i8, ptr %151, i64 %209
  store <8 x i8> %214, ptr %215, align 1, !tbaa !21
  %216 = add nuw i64 %209, 8
  %217 = icmp eq i64 %216, %207
  br i1 %217, label %218, label %208, !llvm.loop !36

218:                                              ; preds = %208
  %219 = and i64 %162, 7
  %220 = or disjoint i64 %207, %152
  %221 = icmp eq i64 %162, %207
  br i1 %221, label %.loopexit.i.i.i, label %.preheader

.preheader:                                       ; preds = %218, %201, %170
  %.ph = phi i64 [ %219, %218 ], [ %202, %201 ], [ %162, %170 ]
  %.ph129 = phi i64 [ %220, %218 ], [ %199, %201 ], [ %152, %170 ]
  br label %222

222:                                              ; preds = %.preheader, %222
  %223 = phi i64 [ %225, %222 ], [ %.ph, %.preheader ]
  %224 = phi i64 [ %228, %222 ], [ %.ph129, %.preheader ]
  %225 = add i64 %223, -1
  %226 = getelementptr inbounds nuw i8, ptr %2, i64 %225
  %227 = load i8, ptr %226, align 1, !tbaa !21
  %228 = add i64 %224, 1
  %229 = getelementptr inbounds nuw i8, ptr %3, i64 %224
  store i8 %227, ptr %229, align 1, !tbaa !21
  %230 = icmp eq i64 %225, 0
  br i1 %230, label %.loopexit.i.i.i, label %222, !llvm.loop !37

.loopexit.i.i.i:                                  ; preds = %222, %218, %198, %168, %165
  %231 = phi i64 [ 0, %165 ], [ %152, %168 ], [ %220, %218 ], [ %199, %198 ], [ %228, %222 ]
  call void @llvm.lifetime.end.p0(ptr nonnull %2) #15
  %232 = add i64 %231, 1
  %233 = tail call ptr @malloc(i64 noundef %232) #14
  %234 = icmp eq ptr %233, null
  br i1 %234, label %235, label %236

235:                                              ; preds = %.loopexit.i.i.i
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

236:                                              ; preds = %.loopexit.i.i.i
  call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %233, ptr noundef nonnull align 1 %3, i64 noundef %231, i1 noundef false) #15
  %237 = getelementptr inbounds nuw i8, ptr %233, i64 %231
  store i8 0, ptr %237, align 1, !tbaa !21
  call void @llvm.lifetime.end.p0(ptr nonnull %3) #15
  %sext.i = shl i64 %231, 32
  %238 = ashr exact i64 %sext.i, 32
  %239 = add nsw i64 %238, 14
  %240 = icmp ugt i64 %239, 2147483647
  br i1 %240, label %241, label %242

241:                                              ; preds = %236
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.32)
  unreachable

242:                                              ; preds = %236
  %243 = add nsw i64 %238, 15
  %244 = tail call ptr @malloc(i64 noundef %243) #14
  %245 = icmp eq ptr %244, null
  br i1 %245, label %246, label %sievesafe__anon_151.exit.i

246:                                              ; preds = %242
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

sievesafe__anon_151.exit.i:                       ; preds = %242
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 dereferenceable(14) %244, ptr noundef nonnull align 1 dereferenceable(14) @str.1, i64 noundef 14, i1 noundef false) #15
  %247 = getelementptr inbounds nuw i8, ptr %244, i64 14
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %247, ptr noundef nonnull align 1 %233, i64 noundef %238, i1 noundef false) #15
  %248 = getelementptr inbounds nuw i8, ptr %244, i64 %239
  store i8 0, ptr %248, align 1, !tbaa !21
  %249 = trunc nuw nsw i64 %239 to i32
  %.fca.0.insert.i.i.i = insertvalue %struct.Array poison, i32 %249, 0
  %.fca.1.insert.i.i.i = insertvalue %struct.Array %.fca.0.insert.i.i.i, ptr %244, 1
  tail call void @free(ptr noundef nonnull %233)
  tail call fastcc void @sievesafe__anon_149(%struct.Array %.fca.1.insert.i.i.i)
  tail call void @free(ptr noundef nonnull %244)
  br label %sievesafe_main.exit

sievesafe_main.exit:                              ; preds = %then20.i, %sievesafe__anon_151.exit.i
  %250 = phi ptr [ %38, %then20.i ], [ %84, %sievesafe__anon_151.exit.i ]
  %.pre-phi.i.i69 = phi i64 [ %.pre-phi.i.i68, %then20.i ], [ %.pre-phi.i.i70, %sievesafe__anon_151.exit.i ]
  %.not62 = phi i1 [ false, %then20.i ], [ %.not64, %sievesafe__anon_151.exit.i ]
  %251 = phi i32 [ 1, %then20.i ], [ 0, %sievesafe__anon_151.exit.i ]
  %252 = load ptr, ptr @stdout_buffer, align 8, !tbaa !10
  %253 = icmp eq ptr %252, null
  br i1 %253, label %254, label %265

254:                                              ; preds = %sievesafe_main.exit
  %255 = tail call dereferenceable_or_null(32) ptr @malloc(i64 noundef 32) #14
  %256 = icmp eq ptr %255, null
  br i1 %256, label %257, label %258

257:                                              ; preds = %254
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

258:                                              ; preds = %254
  store <2 x i64> <i64 8192, i64 0>, ptr %255, align 8, !tbaa !12
  %259 = getelementptr inbounds nuw i8, ptr %255, i64 24
  store i32 1, ptr %259, align 8, !tbaa !14
  %260 = tail call dereferenceable_or_null(8192) ptr @malloc(i64 noundef 8192) #14
  %261 = getelementptr inbounds nuw i8, ptr %255, i64 16
  store ptr %260, ptr %261, align 8, !tbaa !17
  %262 = icmp eq ptr %260, null
  br i1 %262, label %263, label %264

263:                                              ; preds = %258
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

264:                                              ; preds = %258
  store ptr %255, ptr @stdout_buffer, align 8, !tbaa !10
  br label %269

265:                                              ; preds = %sievesafe_main.exit
  %266 = getelementptr inbounds nuw i8, ptr %252, i64 16
  %267 = load ptr, ptr %266, align 8, !tbaa !17
  %268 = icmp eq ptr %267, null
  br i1 %268, label %mml_sys_flush.exit, label %269

269:                                              ; preds = %265, %264
  %270 = phi ptr [ %255, %264 ], [ %252, %265 ]
  %271 = phi ptr [ %260, %264 ], [ %267, %265 ]
  %272 = getelementptr inbounds nuw i8, ptr %270, i64 8
  %273 = load i64, ptr %272, align 8, !tbaa !18
  %274 = icmp eq i64 %273, 0
  br i1 %274, label %mml_sys_flush.exit, label %275

275:                                              ; preds = %269
  %276 = getelementptr inbounds nuw i8, ptr %270, i64 24
  %277 = load i32, ptr %276, align 8, !tbaa !14
  %278 = tail call i64 @"\01_write"(i32 noundef %277, ptr noundef nonnull %271, i64 noundef %273) #15
  store i64 0, ptr %272, align 8, !tbaa !18
  br label %mml_sys_flush.exit

mml_sys_flush.exit:                               ; preds = %265, %269, %275
  br i1 %.not62, label %done.i, label %visit.i

visit.i:                                          ; preds = %mml_sys_flush.exit, %sievesafe__anon_151.exit.i2
  %indvars.iv.i = phi i64 [ %indvars.iv.next.i, %sievesafe__anon_151.exit.i2 ], [ 0, %mml_sys_flush.exit ]
  %slot.i = getelementptr inbounds nuw [16 x i8], ptr %250, i64 %indvars.iv.i
  %279 = getelementptr inbounds nuw i8, ptr %slot.i, i64 8
  %.fca.1.extract.i.i1 = load ptr, ptr %279, align 8
  %280 = icmp eq ptr %.fca.1.extract.i.i1, null
  br i1 %280, label %sievesafe__anon_151.exit.i2, label %281

281:                                              ; preds = %visit.i
  tail call void @free(ptr noundef nonnull %.fca.1.extract.i.i1)
  br label %sievesafe__anon_151.exit.i2

sievesafe__anon_151.exit.i2:                      ; preds = %281, %visit.i
  %indvars.iv.next.i = add nuw nsw i64 %indvars.iv.i, 1
  %exitcond.not.i = icmp eq i64 %indvars.iv.next.i, %.pre-phi.i.i69
  br i1 %exitcond.not.i, label %done.thread.i, label %visit.i

done.i:                                           ; preds = %mml_sys_flush.exit
  %282 = icmp eq ptr %250, null
  br i1 %282, label %sievesafe___free_Array_AN23_007300740064006c00690062003a003a0074007900700065006400650066003a003a0053007400720069006e0067.exit, label %done.thread.i

done.thread.i:                                    ; preds = %sievesafe__anon_151.exit.i2, %done.i
  tail call void @free(ptr noundef nonnull %250)
  br label %sievesafe___free_Array_AN23_007300740064006c00690062003a003a0074007900700065006400650066003a003a0053007400720069006e0067.exit

sievesafe___free_Array_AN23_007300740064006c00690062003a003a0074007900700065006400650066003a003a0053007400720069006e0067.exit: ; preds = %done.i, %done.thread.i
  ret i32 %251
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

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.smax.i32(i32, i32) #7

; Function Attrs: nofree noreturn
declare void @exit(i32 noundef) local_unnamed_addr #10

; Function Attrs: cold nofree noinline noreturn nounwind optsize ssp uwtable(sync)
define internal fastcc void @array_index_fail(i32 noundef %0, i32 noundef %1) unnamed_addr #11 {
  %3 = load ptr, ptr @__stderrp, align 8, !tbaa !38
  %4 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %3, ptr noundef nonnull @.str.33, i32 noundef %1, i32 noundef %0) #15
  %5 = load ptr, ptr @__stderrp, align 8, !tbaa !38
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

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.vector.reduce.add.v4i32(<4 x i32>) #7

attributes #0 = { inlinehint nounwind "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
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
attributes #14 = { allocsize(0) }
attributes #15 = { nounwind }
attributes #16 = { cold noreturn }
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
!10 = !{!11, !11, i64 0}
!11 = !{!"any pointer", !4, i64 0}
!12 = !{!13, !13, i64 0}
!13 = !{!"long", !4, i64 0}
!14 = !{!15, !3, i64 24}
!15 = !{!"", !13, i64 0, !13, i64 8, !16, i64 16, !3, i64 24}
!16 = !{!"p1 omnipotent char", !11, i64 0}
!17 = !{!15, !16, i64 16}
!18 = !{!15, !13, i64 8}
!19 = !{!15, !13, i64 0}
!20 = !{!16, !16, i64 0}
!21 = !{!4, !4, i64 0}
!22 = distinct !{!22, !23}
!23 = !{!"llvm.loop.mustprogress"}
!24 = distinct !{!24, !23}
!25 = distinct !{!25, !26, !27}
!26 = !{!"llvm.loop.isvectorized", i32 1}
!27 = !{!"llvm.loop.unroll.runtime.disable"}
!28 = distinct !{!28, !27, !26}
!29 = distinct !{!29, !26, !27}
!30 = !{!"branch_weights", i32 4, i32 12}
!31 = distinct !{!31, !26, !27}
!32 = distinct !{!32, !27, !26}
!33 = distinct !{!33, !23}
!34 = distinct !{!34, !23, !26, !27}
!35 = !{!"branch_weights", i32 8, i32 56}
!36 = distinct !{!36, !23, !26, !27}
!37 = distinct !{!37, !23, !27, !26}
!38 = !{!39, !39, i64 0}
!39 = !{!"p1 _ZTS7__sFILE", !11, i64 0}
