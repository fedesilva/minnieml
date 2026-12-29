; ModuleID = 'Sieve_opt.bc'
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
define internal fastcc void @sieve__anon_149(%struct.Array %0) unnamed_addr #0 {
entry:
  %.fca.0.extract = extractvalue %struct.Array %0, 0
  %.fca.1.extract = extractvalue %struct.Array %0, 1
  %1 = load ptr, ptr @stdout_buffer, align 8, !tbaa !10
  %2 = icmp eq ptr %1, null
  br i1 %2, label %3, label %14

3:                                                ; preds = %entry
  %4 = tail call dereferenceable_or_null(32) ptr @malloc(i64 noundef 32) #15
  %5 = icmp eq ptr %4, null
  br i1 %5, label %6, label %7

6:                                                ; preds = %3
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

7:                                                ; preds = %3
  store <2 x i64> <i64 8192, i64 0>, ptr %4, align 8, !tbaa !12
  %8 = getelementptr inbounds nuw i8, ptr %4, i64 24
  store i32 1, ptr %8, align 8, !tbaa !14
  %9 = tail call dereferenceable_or_null(8192) ptr @malloc(i64 noundef 8192) #15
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
  %41 = tail call i64 @"\01_write"(i32 noundef %40, ptr noundef nonnull %34, i64 noundef %29) #16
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
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef align 1 %50, ptr noundef align 1 %31, i64 noundef %49, i1 noundef false) #16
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
  %76 = tail call i64 @"\01_write"(i32 noundef %75, ptr noundef nonnull %65, i64 noundef %61) #16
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
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef align 1 %85, ptr noundef align 1 %62, i64 noundef %84, i1 noundef false) #16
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
  %10 = tail call ptr @malloc(i64 noundef %9) #15
  %11 = icmp eq ptr %10, null
  br i1 %11, label %12, label %._crit_edge.i.i

12:                                               ; preds = %7
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

._crit_edge.i.i:                                  ; preds = %7
  %13 = icmp sgt i32 %0, 1
  br i1 %13, label %.preheader.i.i.preheader, label %sieve_array_get__instance_15.exit.i

._crit_edge.i.i.thread:                           ; preds = %entry
  %14 = icmp sgt i32 %0, 1
  br i1 %14, label %.preheader.i.i.preheader, label %.thread.i

.preheader.i.i.preheader:                         ; preds = %._crit_edge.i.i.thread, %._crit_edge.i.i
  %15 = phi ptr [ null, %._crit_edge.i.i.thread ], [ %10, %._crit_edge.i.i ]
  %.pre-phi.i.i52 = phi i64 [ 0, %._crit_edge.i.i.thread ], [ %8, %._crit_edge.i.i ]
  br label %.preheader.i.i

.preheader.i.i:                                   ; preds = %.preheader.i.i.preheader, %34
  %16 = phi i64 [ %17, %34 ], [ 0, %.preheader.i.i.preheader ]
  %17 = add nuw nsw i64 %16, 1
  %18 = getelementptr inbounds nuw [8 x i8], ptr %1, i64 %17
  %19 = load ptr, ptr %18, align 8, !tbaa !20
  %20 = tail call i64 @strlen(ptr noundef nonnull dereferenceable(1) %19) #16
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
  %28 = tail call ptr @malloc(i64 noundef %27) #15
  %29 = icmp eq ptr %28, null
  br i1 %29, label %30, label %31

30:                                               ; preds = %26
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

31:                                               ; preds = %26
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %28, ptr noundef nonnull align 1 %19, i64 noundef %20, i1 noundef false) #16
  %32 = getelementptr inbounds nuw i8, ptr %28, i64 %20
  store i8 0, ptr %32, align 1, !tbaa !21
  %33 = ptrtoint ptr %28 to i64
  br label %34

34:                                               ; preds = %31, %23
  %35 = phi i64 [ %33, %31 ], [ 0, %23 ]
  store i64 %20, ptr %24, align 8
  %36 = getelementptr inbounds nuw i8, ptr %24, i64 8
  store i64 %35, ptr %36, align 8, !tbaa !20
  %37 = icmp eq i64 %17, %.pre-phi.i.i52
  br i1 %37, label %sieve_array_get__instance_15.exit.i, label %.preheader.i.i, !llvm.loop !22

sieve_array_get__instance_15.exit.i:              ; preds = %34, %._crit_edge.i.i
  %38 = phi ptr [ %10, %._crit_edge.i.i ], [ %15, %34 ]
  %.pre-phi.i.i54 = phi i64 [ %8, %._crit_edge.i.i ], [ %.pre-phi.i.i52, %34 ]
  %old.i.i = load %struct.Array, ptr %38, align 8
  %.fca.0.extract.i.i = extractvalue %struct.Array %old.i.i, 0
  %.fca.1.extract.i.i = extractvalue %struct.Array %old.i.i, 1
  %.sroa.0.0.insert.ext.i.i = zext i32 %.fca.0.extract.i.i to i64
  %39 = icmp eq ptr %.fca.1.extract.i.i, null
  %40 = icmp eq i32 %.fca.0.extract.i.i, 0
  %41 = select i1 %39, i1 true, i1 %40
  br i1 %41, label %42, label %43

42:                                               ; preds = %sieve_array_get__instance_15.exit.i
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.18)
  unreachable

43:                                               ; preds = %sieve_array_get__instance_15.exit.i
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
  %59 = phi i64 [ 0, %53 ], [ %.fr63.i, %74 ]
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
  %.fr63.i = freeze i64 %76
  %77 = add nuw nsw i64 %58, 1
  %78 = icmp eq i64 %77, %.sroa.0.0.insert.ext.i.i
  br i1 %78, label %merge5.i, label %57, !llvm.loop !24

merge5.i:                                         ; preds = %74
  %.not.i = icmp eq i64 %.pre-phi.i.i54, 1
  br i1 %.not.i, label %sieve_op.or.2.exit.i, label %then20.i

sieve_op.or.2.exit.i:                             ; preds = %merge5.i
  %79 = trunc i64 %.fr63.i to i32
  %80 = mul i32 %49, %79
  %81 = add i32 %80, -10000001
  %or.cond.i = icmp ult i32 %81, -9999999
  br i1 %or.cond.i, label %then20.i, label %else21.i

then20.i:                                         ; preds = %sieve_op.or.2.exit.i, %merge5.i
  tail call fastcc void @sieve__anon_149(%struct.Array { i32 43, ptr @str.0 })
  br label %sieve_main.exit

else21.i:                                         ; preds = %sieve_op.or.2.exit.i
  %82 = add nuw nsw i32 %80, 1
  %83 = lshr i32 %82, 1
  %84 = icmp eq i32 %79, 0
  br i1 %84, label %91, label %.thread.i

.thread.i:                                        ; preds = %._crit_edge.i.i.thread, %else21.i
  %85 = phi ptr [ %38, %else21.i ], [ null, %._crit_edge.i.i.thread ]
  %.pre-phi.i.i56 = phi i64 [ 1, %else21.i ], [ 0, %._crit_edge.i.i.thread ]
  %.not50 = phi i1 [ false, %else21.i ], [ true, %._crit_edge.i.i.thread ]
  %.fr3.i.i55575962.i = phi i32 [ %80, %else21.i ], [ 10000000, %._crit_edge.i.i.thread ]
  %86 = phi i32 [ %83, %else21.i ], [ 5000000, %._crit_edge.i.i.thread ]
  %87 = zext nneg i32 %86 to i64
  %88 = shl nuw nsw i64 %87, 2
  %calloc.i.i.i = tail call ptr @calloc(i64 1, i64 %88)
  %89 = icmp eq ptr %calloc.i.i.i, null
  br i1 %89, label %90, label %loop.header.us.i.preheader.i.i

90:                                               ; preds = %.thread.i
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

91:                                               ; preds = %else21.i
  tail call fastcc void @array_index_fail() #17
  unreachable

loop.header.us.i.preheader.i.i:                   ; preds = %.thread.i
  tail call void @llvm.experimental.memset.pattern.p0.i32.i64(ptr nonnull align 4 %calloc.i.i.i, i32 1, i64 %87, i1 false)
  store i32 0, ptr %calloc.i.i.i, align 4
  %92 = lshr i32 %.fr3.i.i55575962.i, 1
  br label %loop.header.us.i.i.i

loop.header.us.i.i.i:                             ; preds = %__mml_int_divide.exit.us.i.i.i, %loop.header.us.i.preheader.i.i
  %93 = phi i32 [ %97, %__mml_int_divide.exit.us.i.i.i ], [ %92, %loop.header.us.i.preheader.i.i ]
  %94 = icmp eq i32 %93, 0
  br i1 %94, label %.split.us.i.i.i, label %__mml_int_divide.exit.us.i.i.i

__mml_int_divide.exit.us.i.i.i:                   ; preds = %loop.header.us.i.i.i
  %95 = sdiv i32 %.fr3.i.i55575962.i, %93
  %96 = add i32 %95, %93
  %97 = sdiv i32 %96, 2
  %98 = icmp slt i32 %97, %93
  br i1 %98, label %loop.header.us.i.i.i, label %sieve_isqrt.exit.i.i

.split.us.i.i.i:                                  ; preds = %loop.header.us.i.i.i
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.23)
  unreachable

sieve_isqrt.exit.i.i:                             ; preds = %__mml_int_divide.exit.us.i.i.i
  %.not10.i.i.i = icmp slt i32 %93, 3
  br i1 %.not10.i.i.i, label %iter.check, label %tailrec.then.9.lr.ph.i.i.i

tailrec.then.9.lr.ph.i.i.i:                       ; preds = %sieve_isqrt.exit.i.i
  %99 = lshr i32 %93, 1
  br label %tailrec.then.9.i.i.i

tailrec.then.9.i.i.i:                             ; preds = %sieve_clear_multiples.exit.i.i.i, %tailrec.then.9.lr.ph.i.i.i
  %100 = phi i32 [ 3, %tailrec.then.9.lr.ph.i.i.i ], [ %117, %sieve_clear_multiples.exit.i.i.i ]
  %101 = sdiv i32 %100, 2
  %102 = icmp sgt i32 %101, %99
  br i1 %102, label %iter.check, label %tailrec.else.7.i.i.i.i

tailrec.else.7.i.i.i.i:                           ; preds = %tailrec.then.9.i.i.i, %tailrec.else.10.i.i.i.i
  %103 = phi i32 [ %106, %tailrec.else.10.i.i.i.i ], [ %101, %tailrec.then.9.i.i.i ]
  %104 = sext i32 %103 to i64
  %slot.i.i.i.i.i = getelementptr inbounds [4 x i8], ptr %calloc.i.i.i, i64 %104
  %old.i.i.i.i.i = load i32, ptr %slot.i.i.i.i.i, align 4
  %105 = icmp eq i32 %old.i.i.i.i.i, 1
  br i1 %105, label %sieve_find_next_prime.exit.i.i.i, label %tailrec.else.10.i.i.i.i

tailrec.else.10.i.i.i.i:                          ; preds = %tailrec.else.7.i.i.i.i
  %106 = add i32 %103, 1
  %107 = icmp sgt i32 %106, %99
  br i1 %107, label %iter.check, label %tailrec.else.7.i.i.i.i

sieve_find_next_prime.exit.i.i.i:                 ; preds = %tailrec.else.7.i.i.i.i
  %.not3.i.i.i = icmp eq i32 %103, 0
  br i1 %.not3.i.i.i, label %iter.check, label %tailrec.then.14.i.i.i

tailrec.then.14.i.i.i:                            ; preds = %sieve_find_next_prime.exit.i.i.i
  %108 = shl i32 %103, 1
  %109 = or disjoint i32 %108, 1
  %110 = mul i32 %109, %109
  %111 = sdiv i32 %110, 2
  %112 = icmp slt i32 %111, %86
  br i1 %112, label %tailrec.then.9.i.i.i.i, label %sieve_clear_multiples.exit.i.i.i

tailrec.then.9.i.i.i.i:                           ; preds = %tailrec.then.14.i.i.i, %tailrec.then.9.i.i.i.i
  %113 = phi i32 [ %115, %tailrec.then.9.i.i.i.i ], [ %111, %tailrec.then.14.i.i.i ]
  %114 = sext i32 %113 to i64
  %slot.i.i5.i.i.i = getelementptr inbounds [4 x i8], ptr %calloc.i.i.i, i64 %114
  store i32 0, ptr %slot.i.i5.i.i.i, align 4
  %115 = add i32 %113, %109
  %116 = icmp slt i32 %115, %86
  br i1 %116, label %tailrec.then.9.i.i.i.i, label %sieve_clear_multiples.exit.i.i.i

sieve_clear_multiples.exit.i.i.i:                 ; preds = %tailrec.then.9.i.i.i.i, %tailrec.then.14.i.i.i
  %117 = add i32 %108, 3
  %.not.i.i4.i = icmp sgt i32 %117, %93
  br i1 %.not.i.i4.i, label %iter.check, label %tailrec.then.9.i.i.i

iter.check:                                       ; preds = %sieve_clear_multiples.exit.i.i.i, %sieve_find_next_prime.exit.i.i.i, %tailrec.then.9.i.i.i, %tailrec.else.10.i.i.i.i, %sieve_isqrt.exit.i.i
  %min.iters.check = icmp samesign ult i32 %86, 4
  br i1 %min.iters.check, label %tailrec.then.9.i.i1.i.i.preheader, label %vector.main.loop.iter.check

vector.main.loop.iter.check:                      ; preds = %iter.check
  %min.iters.check76 = icmp samesign ult i32 %86, 16
  br i1 %min.iters.check76, label %vec.epilog.ph, label %vector.ph

vector.ph:                                        ; preds = %vector.main.loop.iter.check
  %n.mod.vf = and i64 %87, 12
  %n.vec = and i64 %87, 2147483632
  br label %vector.body

vector.body:                                      ; preds = %vector.body, %vector.ph
  %index = phi i64 [ 0, %vector.ph ], [ %index.next, %vector.body ]
  %vec.phi = phi <4 x i32> [ <i32 1, i32 0, i32 0, i32 0>, %vector.ph ], [ %122, %vector.body ]
  %vec.phi77 = phi <4 x i32> [ zeroinitializer, %vector.ph ], [ %123, %vector.body ]
  %vec.phi78 = phi <4 x i32> [ zeroinitializer, %vector.ph ], [ %124, %vector.body ]
  %vec.phi79 = phi <4 x i32> [ zeroinitializer, %vector.ph ], [ %125, %vector.body ]
  %118 = getelementptr inbounds nuw [4 x i8], ptr %calloc.i.i.i, i64 %index
  %119 = getelementptr inbounds nuw i8, ptr %118, i64 16
  %120 = getelementptr inbounds nuw i8, ptr %118, i64 32
  %121 = getelementptr inbounds nuw i8, ptr %118, i64 48
  %wide.load = load <4 x i32>, ptr %118, align 4
  %wide.load80 = load <4 x i32>, ptr %119, align 4
  %wide.load81 = load <4 x i32>, ptr %120, align 4
  %wide.load82 = load <4 x i32>, ptr %121, align 4
  %122 = add <4 x i32> %wide.load, %vec.phi
  %123 = add <4 x i32> %wide.load80, %vec.phi77
  %124 = add <4 x i32> %wide.load81, %vec.phi78
  %125 = add <4 x i32> %wide.load82, %vec.phi79
  %index.next = add nuw i64 %index, 16
  %126 = icmp eq i64 %index.next, %n.vec
  br i1 %126, label %middle.block, label %vector.body, !llvm.loop !25

middle.block:                                     ; preds = %vector.body
  %bin.rdx = add <4 x i32> %123, %122
  %bin.rdx83 = add <4 x i32> %124, %bin.rdx
  %bin.rdx84 = add <4 x i32> %125, %bin.rdx83
  %127 = tail call i32 @llvm.vector.reduce.add.v4i32(<4 x i32> %bin.rdx84)
  %cmp.n = icmp eq i64 %n.vec, %87
  br i1 %cmp.n, label %sieve_run_sieve.exit.i, label %vec.epilog.iter.check

vec.epilog.iter.check:                            ; preds = %middle.block
  %min.epilog.iters.check = icmp eq i64 %n.mod.vf, 0
  br i1 %min.epilog.iters.check, label %tailrec.then.9.i.i1.i.i.preheader, label %vec.epilog.ph, !prof !28

vec.epilog.ph:                                    ; preds = %vector.main.loop.iter.check, %vec.epilog.iter.check
  %vec.epilog.resume.val = phi i64 [ %n.vec, %vec.epilog.iter.check ], [ 0, %vector.main.loop.iter.check ]
  %bc.merge.rdx = phi i32 [ %127, %vec.epilog.iter.check ], [ 1, %vector.main.loop.iter.check ]
  %n.vec86 = and i64 %87, 2147483644
  %128 = insertelement <4 x i32> <i32 poison, i32 0, i32 0, i32 0>, i32 %bc.merge.rdx, i64 0
  br label %vec.epilog.vector.body

vec.epilog.vector.body:                           ; preds = %vec.epilog.vector.body, %vec.epilog.ph
  %index87 = phi i64 [ %vec.epilog.resume.val, %vec.epilog.ph ], [ %index.next90, %vec.epilog.vector.body ]
  %vec.phi88 = phi <4 x i32> [ %128, %vec.epilog.ph ], [ %130, %vec.epilog.vector.body ]
  %129 = getelementptr inbounds nuw [4 x i8], ptr %calloc.i.i.i, i64 %index87
  %wide.load89 = load <4 x i32>, ptr %129, align 4
  %130 = add <4 x i32> %wide.load89, %vec.phi88
  %index.next90 = add nuw i64 %index87, 4
  %131 = icmp eq i64 %index.next90, %n.vec86
  br i1 %131, label %vec.epilog.middle.block, label %vec.epilog.vector.body, !llvm.loop !29

vec.epilog.middle.block:                          ; preds = %vec.epilog.vector.body
  %132 = tail call i32 @llvm.vector.reduce.add.v4i32(<4 x i32> %130)
  %cmp.n91 = icmp eq i64 %n.vec86, %87
  br i1 %cmp.n91, label %sieve_run_sieve.exit.i, label %tailrec.then.9.i.i1.i.i.preheader

tailrec.then.9.i.i1.i.i.preheader:                ; preds = %iter.check, %vec.epilog.iter.check, %vec.epilog.middle.block
  %indvars.iv.i.i.i.i.ph = phi i64 [ 0, %iter.check ], [ %n.vec, %vec.epilog.iter.check ], [ %n.vec86, %vec.epilog.middle.block ]
  %.ph96 = phi i32 [ 1, %iter.check ], [ %127, %vec.epilog.iter.check ], [ %132, %vec.epilog.middle.block ]
  br label %tailrec.then.9.i.i1.i.i

tailrec.then.9.i.i1.i.i:                          ; preds = %tailrec.then.9.i.i1.i.i.preheader, %tailrec.then.9.i.i1.i.i
  %indvars.iv.i.i.i.i = phi i64 [ %indvars.iv.next.i.i.i.i, %tailrec.then.9.i.i1.i.i ], [ %indvars.iv.i.i.i.i.ph, %tailrec.then.9.i.i1.i.i.preheader ]
  %133 = phi i32 [ %134, %tailrec.then.9.i.i1.i.i ], [ %.ph96, %tailrec.then.9.i.i1.i.i.preheader ]
  %slot.i.i.i2.i.i = getelementptr inbounds nuw [4 x i8], ptr %calloc.i.i.i, i64 %indvars.iv.i.i.i.i
  %old.i.i.i3.i.i = load i32, ptr %slot.i.i.i2.i.i, align 4
  %indvars.iv.next.i.i.i.i = add nuw nsw i64 %indvars.iv.i.i.i.i, 1
  %134 = add i32 %old.i.i.i3.i.i, %133
  %exitcond.not.i.i.i.i = icmp eq i64 %indvars.iv.next.i.i.i.i, %87
  br i1 %exitcond.not.i.i.i.i, label %sieve_run_sieve.exit.i, label %tailrec.then.9.i.i1.i.i, !llvm.loop !30

sieve_run_sieve.exit.i:                           ; preds = %tailrec.then.9.i.i1.i.i, %vec.epilog.middle.block, %middle.block
  %.lcssa71 = phi i32 [ %132, %vec.epilog.middle.block ], [ %127, %middle.block ], [ %134, %tailrec.then.9.i.i1.i.i ]
  tail call void @free(ptr noundef nonnull %calloc.i.i.i)
  call void @llvm.lifetime.start.p0(ptr nonnull %3) #16
  call void @llvm.lifetime.start.p0(ptr nonnull %2) #16
  %135 = icmp slt i32 %.lcssa71, 0
  br i1 %135, label %136, label %139

136:                                              ; preds = %sieve_run_sieve.exit.i
  %137 = getelementptr inbounds nuw i8, ptr %3, i64 1
  store i8 45, ptr %3, align 1, !tbaa !21
  %138 = sub i32 0, %.lcssa71
  br label %139

139:                                              ; preds = %136, %sieve_run_sieve.exit.i
  %140 = phi ptr [ %137, %136 ], [ %3, %sieve_run_sieve.exit.i ]
  %141 = phi i64 [ 1, %136 ], [ 0, %sieve_run_sieve.exit.i ]
  %142 = phi i32 [ %138, %136 ], [ %.lcssa71, %sieve_run_sieve.exit.i ]
  br label %143

143:                                              ; preds = %143, %139
  %144 = phi i32 [ %142, %139 ], [ %146, %143 ]
  %145 = phi i64 [ 0, %139 ], [ %151, %143 ]
  %146 = udiv i32 %144, 10
  %147 = mul i32 %146, 246
  %148 = add i32 %147, %144
  %149 = trunc i32 %148 to i8
  %150 = add i8 %149, 48
  %151 = add i64 %145, 1
  %152 = getelementptr inbounds nuw i8, ptr %2, i64 %145
  store i8 %150, ptr %152, align 1, !tbaa !21
  %153 = icmp ult i32 %144, 10
  br i1 %153, label %154, label %143, !llvm.loop !31

154:                                              ; preds = %143
  %155 = add i64 %151, %141
  %156 = icmp ugt i64 %155, 11
  br i1 %156, label %.loopexit.i.i.i, label %157

157:                                              ; preds = %154
  %158 = icmp eq i64 %151, 0
  br i1 %158, label %.loopexit.i.i.i, label %159

159:                                              ; preds = %157
  %160 = icmp ult i64 %151, 8
  br i1 %160, label %.preheader, label %161

161:                                              ; preds = %159
  %162 = icmp ult i64 %151, 64
  br i1 %162, label %194, label %163

163:                                              ; preds = %161
  %164 = and i64 %151, -64
  br label %165

165:                                              ; preds = %165, %163
  %166 = phi i64 [ 0, %163 ], [ %185, %165 ]
  %167 = sub i64 %145, %166
  %168 = getelementptr inbounds nuw i8, ptr %2, i64 %167
  %169 = getelementptr inbounds i8, ptr %168, i64 -15
  %170 = getelementptr inbounds i8, ptr %168, i64 -31
  %171 = getelementptr inbounds i8, ptr %168, i64 -47
  %172 = getelementptr inbounds i8, ptr %168, i64 -63
  %173 = load <16 x i8>, ptr %169, align 1, !tbaa !21
  %174 = load <16 x i8>, ptr %170, align 1, !tbaa !21
  %175 = load <16 x i8>, ptr %171, align 1, !tbaa !21
  %176 = load <16 x i8>, ptr %172, align 1, !tbaa !21
  %177 = shufflevector <16 x i8> %173, <16 x i8> poison, <16 x i32> <i32 15, i32 14, i32 13, i32 12, i32 11, i32 10, i32 9, i32 8, i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %178 = shufflevector <16 x i8> %174, <16 x i8> poison, <16 x i32> <i32 15, i32 14, i32 13, i32 12, i32 11, i32 10, i32 9, i32 8, i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %179 = shufflevector <16 x i8> %175, <16 x i8> poison, <16 x i32> <i32 15, i32 14, i32 13, i32 12, i32 11, i32 10, i32 9, i32 8, i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %180 = shufflevector <16 x i8> %176, <16 x i8> poison, <16 x i32> <i32 15, i32 14, i32 13, i32 12, i32 11, i32 10, i32 9, i32 8, i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %181 = getelementptr inbounds nuw i8, ptr %140, i64 %166
  %182 = getelementptr inbounds nuw i8, ptr %181, i64 16
  %183 = getelementptr inbounds nuw i8, ptr %181, i64 32
  %184 = getelementptr inbounds nuw i8, ptr %181, i64 48
  store <16 x i8> %177, ptr %181, align 1, !tbaa !21
  store <16 x i8> %178, ptr %182, align 1, !tbaa !21
  store <16 x i8> %179, ptr %183, align 1, !tbaa !21
  store <16 x i8> %180, ptr %184, align 1, !tbaa !21
  %185 = add nuw i64 %166, 64
  %186 = icmp eq i64 %185, %164
  br i1 %186, label %187, label %165, !llvm.loop !32

187:                                              ; preds = %165
  %188 = or disjoint i64 %164, %141
  %189 = icmp eq i64 %151, %164
  br i1 %189, label %.loopexit.i.i.i, label %190

190:                                              ; preds = %187
  %191 = and i64 %151, 63
  %192 = and i64 %151, 56
  %193 = icmp eq i64 %192, 0
  br i1 %193, label %.preheader, label %194, !prof !33

194:                                              ; preds = %190, %161
  %195 = phi i64 [ %164, %190 ], [ 0, %161 ]
  %196 = and i64 %151, -8
  br label %197

197:                                              ; preds = %197, %194
  %198 = phi i64 [ %195, %194 ], [ %205, %197 ]
  %199 = sub i64 %145, %198
  %200 = getelementptr inbounds nuw i8, ptr %2, i64 %199
  %201 = getelementptr inbounds i8, ptr %200, i64 -7
  %202 = load <8 x i8>, ptr %201, align 1, !tbaa !21
  %203 = shufflevector <8 x i8> %202, <8 x i8> poison, <8 x i32> <i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %204 = getelementptr inbounds nuw i8, ptr %140, i64 %198
  store <8 x i8> %203, ptr %204, align 1, !tbaa !21
  %205 = add nuw i64 %198, 8
  %206 = icmp eq i64 %205, %196
  br i1 %206, label %207, label %197, !llvm.loop !34

207:                                              ; preds = %197
  %208 = and i64 %151, 7
  %209 = or disjoint i64 %196, %141
  %210 = icmp eq i64 %151, %196
  br i1 %210, label %.loopexit.i.i.i, label %.preheader

.preheader:                                       ; preds = %207, %190, %159
  %.ph = phi i64 [ %208, %207 ], [ %191, %190 ], [ %151, %159 ]
  %.ph93 = phi i64 [ %209, %207 ], [ %188, %190 ], [ %141, %159 ]
  br label %211

211:                                              ; preds = %.preheader, %211
  %212 = phi i64 [ %214, %211 ], [ %.ph, %.preheader ]
  %213 = phi i64 [ %217, %211 ], [ %.ph93, %.preheader ]
  %214 = add i64 %212, -1
  %215 = getelementptr inbounds nuw i8, ptr %2, i64 %214
  %216 = load i8, ptr %215, align 1, !tbaa !21
  %217 = add i64 %213, 1
  %218 = getelementptr inbounds nuw i8, ptr %3, i64 %213
  store i8 %216, ptr %218, align 1, !tbaa !21
  %219 = icmp eq i64 %214, 0
  br i1 %219, label %.loopexit.i.i.i, label %211, !llvm.loop !35

.loopexit.i.i.i:                                  ; preds = %211, %207, %187, %157, %154
  %220 = phi i64 [ 0, %154 ], [ %141, %157 ], [ %209, %207 ], [ %188, %187 ], [ %217, %211 ]
  call void @llvm.lifetime.end.p0(ptr nonnull %2) #16
  %221 = add i64 %220, 1
  %222 = tail call ptr @malloc(i64 noundef %221) #15
  %223 = icmp eq ptr %222, null
  br i1 %223, label %224, label %225

224:                                              ; preds = %.loopexit.i.i.i
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

225:                                              ; preds = %.loopexit.i.i.i
  call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %222, ptr noundef nonnull align 1 %3, i64 noundef %220, i1 noundef false) #16
  %226 = getelementptr inbounds nuw i8, ptr %222, i64 %220
  store i8 0, ptr %226, align 1, !tbaa !21
  call void @llvm.lifetime.end.p0(ptr nonnull %3) #16
  %sext.i = shl i64 %220, 32
  %227 = ashr exact i64 %sext.i, 32
  %228 = add nsw i64 %227, 14
  %229 = icmp ugt i64 %228, 2147483647
  br i1 %229, label %230, label %231

230:                                              ; preds = %225
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.32)
  unreachable

231:                                              ; preds = %225
  %232 = add nsw i64 %227, 15
  %233 = tail call ptr @malloc(i64 noundef %232) #15
  %234 = icmp eq ptr %233, null
  br i1 %234, label %235, label %sieve__anon_151.exit.i

235:                                              ; preds = %231
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

sieve__anon_151.exit.i:                           ; preds = %231
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 dereferenceable(14) %233, ptr noundef nonnull align 1 dereferenceable(14) @str.1, i64 noundef 14, i1 noundef false) #16
  %236 = getelementptr inbounds nuw i8, ptr %233, i64 14
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %236, ptr noundef nonnull align 1 %222, i64 noundef %227, i1 noundef false) #16
  %237 = getelementptr inbounds nuw i8, ptr %233, i64 %228
  store i8 0, ptr %237, align 1, !tbaa !21
  %238 = trunc nuw nsw i64 %228 to i32
  %.fca.0.insert.i.i.i = insertvalue %struct.Array poison, i32 %238, 0
  %.fca.1.insert.i.i.i = insertvalue %struct.Array %.fca.0.insert.i.i.i, ptr %233, 1
  tail call void @free(ptr noundef nonnull %222)
  tail call fastcc void @sieve__anon_149(%struct.Array %.fca.1.insert.i.i.i)
  tail call void @free(ptr noundef nonnull %233)
  br label %sieve_main.exit

sieve_main.exit:                                  ; preds = %then20.i, %sieve__anon_151.exit.i
  %239 = phi ptr [ %38, %then20.i ], [ %85, %sieve__anon_151.exit.i ]
  %.pre-phi.i.i55 = phi i64 [ %.pre-phi.i.i54, %then20.i ], [ %.pre-phi.i.i56, %sieve__anon_151.exit.i ]
  %.not48 = phi i1 [ false, %then20.i ], [ %.not50, %sieve__anon_151.exit.i ]
  %240 = phi i32 [ 1, %then20.i ], [ 0, %sieve__anon_151.exit.i ]
  %241 = load ptr, ptr @stdout_buffer, align 8, !tbaa !10
  %242 = icmp eq ptr %241, null
  br i1 %242, label %243, label %254

243:                                              ; preds = %sieve_main.exit
  %244 = tail call dereferenceable_or_null(32) ptr @malloc(i64 noundef 32) #15
  %245 = icmp eq ptr %244, null
  br i1 %245, label %246, label %247

246:                                              ; preds = %243
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

247:                                              ; preds = %243
  store <2 x i64> <i64 8192, i64 0>, ptr %244, align 8, !tbaa !12
  %248 = getelementptr inbounds nuw i8, ptr %244, i64 24
  store i32 1, ptr %248, align 8, !tbaa !14
  %249 = tail call dereferenceable_or_null(8192) ptr @malloc(i64 noundef 8192) #15
  %250 = getelementptr inbounds nuw i8, ptr %244, i64 16
  store ptr %249, ptr %250, align 8, !tbaa !17
  %251 = icmp eq ptr %249, null
  br i1 %251, label %252, label %253

252:                                              ; preds = %247
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

253:                                              ; preds = %247
  store ptr %244, ptr @stdout_buffer, align 8, !tbaa !10
  br label %258

254:                                              ; preds = %sieve_main.exit
  %255 = getelementptr inbounds nuw i8, ptr %241, i64 16
  %256 = load ptr, ptr %255, align 8, !tbaa !17
  %257 = icmp eq ptr %256, null
  br i1 %257, label %mml_sys_flush.exit, label %258

258:                                              ; preds = %254, %253
  %259 = phi ptr [ %244, %253 ], [ %241, %254 ]
  %260 = phi ptr [ %249, %253 ], [ %256, %254 ]
  %261 = getelementptr inbounds nuw i8, ptr %259, i64 8
  %262 = load i64, ptr %261, align 8, !tbaa !18
  %263 = icmp eq i64 %262, 0
  br i1 %263, label %mml_sys_flush.exit, label %264

264:                                              ; preds = %258
  %265 = getelementptr inbounds nuw i8, ptr %259, i64 24
  %266 = load i32, ptr %265, align 8, !tbaa !14
  %267 = tail call i64 @"\01_write"(i32 noundef %266, ptr noundef nonnull %260, i64 noundef %262) #16
  store i64 0, ptr %261, align 8, !tbaa !18
  br label %mml_sys_flush.exit

mml_sys_flush.exit:                               ; preds = %254, %258, %264
  br i1 %.not48, label %done.i, label %visit.i

visit.i:                                          ; preds = %mml_sys_flush.exit, %sieve__anon_151.exit.i2
  %indvars.iv.i = phi i64 [ %indvars.iv.next.i, %sieve__anon_151.exit.i2 ], [ 0, %mml_sys_flush.exit ]
  %slot.i = getelementptr inbounds nuw [16 x i8], ptr %239, i64 %indvars.iv.i
  %268 = getelementptr inbounds nuw i8, ptr %slot.i, i64 8
  %.fca.1.extract.i.i1 = load ptr, ptr %268, align 8
  %269 = icmp eq ptr %.fca.1.extract.i.i1, null
  br i1 %269, label %sieve__anon_151.exit.i2, label %270

270:                                              ; preds = %visit.i
  tail call void @free(ptr noundef nonnull %.fca.1.extract.i.i1)
  br label %sieve__anon_151.exit.i2

sieve__anon_151.exit.i2:                          ; preds = %270, %visit.i
  %indvars.iv.next.i = add nuw nsw i64 %indvars.iv.i, 1
  %exitcond.not.i = icmp eq i64 %indvars.iv.next.i, %.pre-phi.i.i55
  br i1 %exitcond.not.i, label %done.thread.i, label %visit.i

done.i:                                           ; preds = %mml_sys_flush.exit
  %271 = icmp eq ptr %239, null
  br i1 %271, label %sieve___free_Array_AN23_007300740064006c00690062003a003a0074007900700065006400650066003a003a0053007400720069006e0067.exit, label %done.thread.i

done.thread.i:                                    ; preds = %sieve__anon_151.exit.i2, %done.i
  tail call void @free(ptr noundef nonnull %239)
  br label %sieve___free_Array_AN23_007300740064006c00690062003a003a0074007900700065006400650066003a003a0053007400720069006e0067.exit

sieve___free_Array_AN23_007300740064006c00690062003a003a0074007900700065006400650066003a003a0053007400720069006e0067.exit: ; preds = %done.i, %done.thread.i
  ret i32 %240
}

; Function Attrs: mustprogress nofree nounwind willreturn allockind("alloc,uninitialized") allocsize(0) memory(inaccessiblemem: readwrite, errnomem: write)
declare noalias noundef ptr @malloc(i64 noundef) local_unnamed_addr #2

; Function Attrs: cold noreturn nounwind ssp uwtable(sync)
define internal fastcc void @mml_panic(ptr noundef %0) unnamed_addr #3 {
  %2 = tail call i64 @"\01_write"(i32 noundef 2, ptr noundef nonnull @.str.30, i64 noundef 7) #16
  %3 = tail call i64 @strlen(ptr noundef nonnull dereferenceable(1) %0) #16
  %4 = tail call i64 @"\01_write"(i32 noundef 2, ptr noundef nonnull %0, i64 noundef %3) #16
  %5 = tail call i64 @"\01_write"(i32 noundef 2, ptr noundef nonnull @.str.1, i64 noundef 1) #16
  tail call void @abort() #18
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
define internal fastcc void @array_index_fail() unnamed_addr #11 {
  %1 = load ptr, ptr @__stderrp, align 8, !tbaa !36
  %2 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %1, ptr noundef nonnull @.str.33, i32 noundef 0, i32 noundef 0) #16
  %3 = load ptr, ptr @__stderrp, align 8, !tbaa !36
  %4 = tail call i32 @fflush(ptr noundef %3)
  tail call void @exit(i32 noundef 1) #18
  unreachable
}

; Function Attrs: nofree nounwind
declare noundef i32 @fprintf(ptr noundef captures(none), ptr noundef readonly captures(none), ...) local_unnamed_addr #12

; Function Attrs: nofree nounwind
declare noundef i32 @fflush(ptr noundef captures(none)) local_unnamed_addr #12

; Function Attrs: nofree nounwind willreturn allockind("alloc,zeroed") allocsize(0,1) memory(inaccessiblemem: readwrite, errnomem: write)
declare noalias noundef ptr @calloc(i64 noundef, i64 noundef) local_unnamed_addr #13

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.experimental.memset.pattern.p0.i32.i64(ptr writeonly captures(none), i32, i64, i1 immarg) #14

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
attributes #14 = { nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #15 = { allocsize(0) }
attributes #16 = { nounwind }
attributes #17 = { cold noreturn }
attributes #18 = { cold noreturn nounwind }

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
!28 = !{!"branch_weights", i32 4, i32 12}
!29 = distinct !{!29, !26, !27}
!30 = distinct !{!30, !27, !26}
!31 = distinct !{!31, !23}
!32 = distinct !{!32, !23, !26, !27}
!33 = !{!"branch_weights", i32 8, i32 56}
!34 = distinct !{!34, !23, !26, !27}
!35 = distinct !{!35, !23, !27, !26}
!36 = !{!37, !37, i64 0}
!37 = !{!"p1 _ZTS7__sFILE", !11, i64 0}
