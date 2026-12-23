; ModuleID = 'Nqueens_opt.bc'
source_filename = "llvm-link"
target datalayout = "e-m:o-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-n32:64-S128-Fn32"
target triple = "arm64-apple-macosx26.0.0"

%struct.IntArray = type { i32, ptr }

@str.0 = private unnamed_addr constant [14 x i8] c"Solutions for ", align 1
@str.1 = private unnamed_addr constant [9 x i8] c"-queens: ", align 1
@.str.1 = private unnamed_addr constant [2 x i8] c"\0A\00", align 1
@.str.3 = private unnamed_addr constant [36 x i8] c"substring: negative index or length\00", align 1
@.str.22 = private unnamed_addr constant [8 x i8] c"panic: \00", align 1
@.str.23 = private unnamed_addr constant [14 x i8] c"out of memory\00", align 1
@stdout_buffer = internal unnamed_addr global ptr null, align 8
@.str.24 = private unnamed_addr constant [27 x i8] c"length exceeds Int32 range\00", align 1

; Function Attrs: nounwind
define internal void @nqueens_main() local_unnamed_addr #0 {
entry:
  %0 = tail call dereferenceable_or_null(48) ptr @malloc(i64 noundef 48) #12
  %1 = icmp eq ptr %0, null
  br i1 %1, label %2, label %nqueens__anon_140.exit

2:                                                ; preds = %entry
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.23)
  unreachable

nqueens__anon_140.exit:                           ; preds = %entry
  %.fca.1.insert.i = insertvalue %struct.IntArray { i32 12, ptr poison }, ptr %0, 1
  %3 = tail call fastcc i32 @nqueens_solve_cols(%struct.IntArray %.fca.1.insert.i, i32 0)
  %4 = tail call [2 x i64] @int_to_str(i32 12)
  %.fca.0.extract.i = extractvalue [2 x i64] %4, 0
  %.fca.1.extract.i = extractvalue [2 x i64] %4, 1
  %5 = inttoptr i64 %.fca.1.extract.i to ptr
  %6 = tail call [2 x i64] @int_to_str(i32 %3)
  %.fca.1.extract.i4 = extractvalue [2 x i64] %6, 1
  %7 = inttoptr i64 %.fca.1.extract.i4 to ptr
  %.not = icmp eq i64 %.fca.1.extract.i4, 0
  br i1 %.not, label %8, label %13

8:                                                ; preds = %nqueens__anon_140.exit
  %9 = tail call dereferenceable_or_null(10) ptr @malloc(i64 noundef 10) #12
  %10 = icmp eq ptr %9, null
  br i1 %10, label %11, label %concat.exit.thread

11:                                               ; preds = %8
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.23)
  unreachable

concat.exit.thread:                               ; preds = %8
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 dereferenceable(9) %9, ptr noundef nonnull align 1 dereferenceable(9) @str.1, i64 noundef 9, i1 noundef false) #13
  %12 = getelementptr inbounds nuw i8, ptr %9, i64 9
  store i8 0, ptr %12, align 1, !tbaa !10
  br label %nqueens__anon_142.exit

13:                                               ; preds = %nqueens__anon_140.exit
  %.fca.0.extract.i2 = extractvalue [2 x i64] %6, 0
  %.sroa.0.0.insert.ext.i.i = shl i64 %.fca.0.extract.i2, 32
  %14 = ashr exact i64 %.sroa.0.0.insert.ext.i.i, 32
  %15 = add nsw i64 %14, 9
  %16 = icmp ugt i64 %15, 2147483647
  br i1 %16, label %17, label %18

17:                                               ; preds = %13
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.24)
  unreachable

18:                                               ; preds = %13
  %19 = add nsw i64 %14, 10
  %20 = tail call ptr @malloc(i64 noundef %19) #12
  %21 = icmp eq ptr %20, null
  br i1 %21, label %22, label %23

22:                                               ; preds = %18
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.23)
  unreachable

23:                                               ; preds = %18
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 dereferenceable(9) %20, ptr noundef nonnull align 1 dereferenceable(9) @str.1, i64 noundef 9, i1 noundef false) #13
  %24 = getelementptr inbounds nuw i8, ptr %20, i64 9
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %24, ptr noundef nonnull align 1 %7, i64 noundef %14, i1 noundef false) #13
  %25 = getelementptr inbounds nuw i8, ptr %20, i64 %15
  store i8 0, ptr %25, align 1, !tbaa !10
  tail call void @free(ptr noundef nonnull %7)
  br label %nqueens__anon_142.exit

nqueens__anon_142.exit:                           ; preds = %concat.exit.thread, %23
  %.in49 = phi ptr [ %9, %concat.exit.thread ], [ %20, %23 ]
  %.sroa.0.sroa.0.0.extract.trunc.i.i48 = phi i64 [ 9, %concat.exit.thread ], [ %15, %23 ]
  %26 = ptrtoint ptr %.in49 to i64
  %.sroa.0.0.insert.ext30.i.i = and i64 %.fca.0.extract.i, 4294967295
  %.fca.0.insert27.i.i = insertvalue [2 x i64] poison, i64 %.sroa.0.0.insert.ext30.i.i, 0
  %.fca.1.insert29.i.i = insertvalue [2 x i64] %.fca.0.insert27.i.i, i64 %.fca.1.extract.i, 1
  %.fca.0.insert10.i.i9 = insertvalue [2 x i64] poison, i64 %.sroa.0.sroa.0.0.extract.trunc.i.i48, 0
  %.fca.1.insert12.i.i10 = insertvalue [2 x i64] %.fca.0.insert10.i.i9, i64 %26, 1
  %27 = tail call [2 x i64] @concat([2 x i64] %.fca.1.insert29.i.i, [2 x i64] %.fca.1.insert12.i.i10)
  %.fca.0.extract.i.i11 = extractvalue [2 x i64] %27, 0
  %.fca.1.extract.i.i13 = extractvalue [2 x i64] %27, 1
  %28 = inttoptr i64 %.fca.1.extract.i.i13 to ptr
  tail call void @free(ptr noundef nonnull %.in49)
  %29 = icmp eq i64 %.fca.1.extract.i, 0
  br i1 %29, label %nqueens__anon_142.exit19, label %30

30:                                               ; preds = %nqueens__anon_142.exit
  tail call void @free(ptr noundef nonnull %5)
  br label %nqueens__anon_142.exit19

nqueens__anon_142.exit19:                         ; preds = %nqueens__anon_142.exit, %30
  %.not38 = icmp eq i64 %.fca.1.extract.i.i13, 0
  br i1 %.not38, label %31, label %36

31:                                               ; preds = %nqueens__anon_142.exit19
  %32 = tail call dereferenceable_or_null(15) ptr @malloc(i64 noundef 15) #12
  %33 = icmp eq ptr %32, null
  br i1 %33, label %34, label %concat.exit37.thread

34:                                               ; preds = %31
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.23)
  unreachable

concat.exit37.thread:                             ; preds = %31
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 dereferenceable(14) %32, ptr noundef nonnull align 1 dereferenceable(14) @str.0, i64 noundef 14, i1 noundef false) #13
  %35 = getelementptr inbounds nuw i8, ptr %32, i64 14
  store i8 0, ptr %35, align 1, !tbaa !10
  br label %nqueens__anon_142.exit29

36:                                               ; preds = %nqueens__anon_142.exit19
  %.sroa.0.0.insert.ext.i.i20 = shl i64 %.fca.0.extract.i.i11, 32
  %37 = ashr exact i64 %.sroa.0.0.insert.ext.i.i20, 32
  %38 = add nsw i64 %37, 14
  %39 = icmp ugt i64 %38, 2147483647
  br i1 %39, label %40, label %41

40:                                               ; preds = %36
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.24)
  unreachable

41:                                               ; preds = %36
  %42 = add nsw i64 %37, 15
  %43 = tail call ptr @malloc(i64 noundef %42) #12
  %44 = icmp eq ptr %43, null
  br i1 %44, label %45, label %46

45:                                               ; preds = %41
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.23)
  unreachable

46:                                               ; preds = %41
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 dereferenceable(14) %43, ptr noundef nonnull align 1 dereferenceable(14) @str.0, i64 noundef 14, i1 noundef false) #13
  %47 = getelementptr inbounds nuw i8, ptr %43, i64 14
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %47, ptr noundef nonnull align 1 %28, i64 noundef %37, i1 noundef false) #13
  %48 = getelementptr inbounds nuw i8, ptr %43, i64 %38
  store i8 0, ptr %48, align 1, !tbaa !10
  tail call void @free(ptr noundef nonnull %28)
  br label %nqueens__anon_142.exit29

nqueens__anon_142.exit29:                         ; preds = %concat.exit37.thread, %46
  %.in3953 = phi ptr [ %32, %concat.exit37.thread ], [ %43, %46 ]
  %.sroa.0.sroa.0.0.extract.trunc.i.i2452 = phi i64 [ 14, %concat.exit37.thread ], [ %38, %46 ]
  %49 = ptrtoint ptr %.in3953 to i64
  %.fca.0.insert.i32 = insertvalue [2 x i64] poison, i64 %.sroa.0.sroa.0.0.extract.trunc.i.i2452, 0
  %.fca.1.insert.i33 = insertvalue [2 x i64] %.fca.0.insert.i32, i64 %49, 1
  tail call void @println([2 x i64] %.fca.1.insert.i33)
  tail call void @free(ptr noundef nonnull %.in3953)
  tail call void @free(ptr noundef nonnull %0)
  ret void
}

; Function Attrs: nofree nosync nounwind memory(readwrite, inaccessiblemem: none, target_mem: none)
define internal fastcc i32 @nqueens_solve_cols(%struct.IntArray %0, i32 %1) unnamed_addr #1 {
entry:
  br label %tailrecurse

tailrecurse:                                      ; preds = %tailrec.else.11.us.preheader, %entry
  %accumulator.tr = phi i32 [ 0, %entry ], [ %27, %tailrec.else.11.us.preheader ]
  %.tr1 = phi i32 [ %1, %entry ], [ %3, %tailrec.else.11.us.preheader ]
  %.fr9 = freeze i32 %.tr1
  %.not2.i.i = icmp slt i32 %.fr9, 1
  %.fca.1.extract.i.i.i = extractvalue %struct.IntArray %0, 1
  %wide.trip.count.i.i = zext nneg i32 %.fr9 to i64
  %2 = getelementptr inbounds nuw [4 x i8], ptr %.fca.1.extract.i.i.i, i64 %wide.trip.count.i.i
  %3 = add nsw i32 %.fr9, 1
  br i1 %.not2.i.i, label %tailrec.else.11.us.preheader, label %entry.split

tailrec.else.11.us.preheader:                     ; preds = %tailrecurse
  %4 = sext i32 %.fr9 to i64
  %5 = getelementptr inbounds [4 x i8], ptr %.fca.1.extract.i.i.i, i64 %4
  store i32 0, ptr %5, align 4, !tbaa !11
  %6 = tail call fastcc i32 @nqueens_solve_cols(%struct.IntArray %0, i32 %3)
  store i32 1, ptr %5, align 4, !tbaa !11
  %7 = tail call fastcc i32 @nqueens_solve_cols(%struct.IntArray %0, i32 %3)
  %8 = add nsw i32 %7, %6
  store i32 2, ptr %5, align 4, !tbaa !11
  %9 = tail call fastcc i32 @nqueens_solve_cols(%struct.IntArray %0, i32 %3)
  %10 = add nsw i32 %9, %8
  store i32 3, ptr %5, align 4, !tbaa !11
  %11 = tail call fastcc i32 @nqueens_solve_cols(%struct.IntArray %0, i32 %3)
  %12 = add nsw i32 %11, %10
  store i32 4, ptr %5, align 4, !tbaa !11
  %13 = tail call fastcc i32 @nqueens_solve_cols(%struct.IntArray %0, i32 %3)
  %14 = add nsw i32 %13, %12
  store i32 5, ptr %5, align 4, !tbaa !11
  %15 = tail call fastcc i32 @nqueens_solve_cols(%struct.IntArray %0, i32 %3)
  %16 = add nsw i32 %15, %14
  store i32 6, ptr %5, align 4, !tbaa !11
  %17 = tail call fastcc i32 @nqueens_solve_cols(%struct.IntArray %0, i32 %3)
  %18 = add nsw i32 %17, %16
  store i32 7, ptr %5, align 4, !tbaa !11
  %19 = tail call fastcc i32 @nqueens_solve_cols(%struct.IntArray %0, i32 %3)
  %20 = add nsw i32 %19, %18
  store i32 8, ptr %5, align 4, !tbaa !11
  %21 = tail call fastcc i32 @nqueens_solve_cols(%struct.IntArray %0, i32 %3)
  %22 = add nsw i32 %21, %20
  store i32 9, ptr %5, align 4, !tbaa !11
  %23 = tail call fastcc i32 @nqueens_solve_cols(%struct.IntArray %0, i32 %3)
  %24 = add nsw i32 %23, %22
  store i32 10, ptr %5, align 4, !tbaa !11
  %25 = tail call fastcc i32 @nqueens_solve_cols(%struct.IntArray %0, i32 %3)
  %26 = add nsw i32 %25, %24
  store i32 11, ptr %5, align 4, !tbaa !11
  %27 = add i32 %accumulator.tr, %26
  br label %tailrecurse

entry.split:                                      ; preds = %tailrecurse
  %28 = icmp eq i32 %.fr9, 11
  br i1 %28, label %tailrec.else.9.i.i.us, label %tailrec.else.9.i.i

tailrec.else.9.i.i.us:                            ; preds = %entry.split, %loop.header.i.i.us
  %indvars.iv.i.i.us = phi i64 [ %indvars.iv.next.i.i.us, %loop.header.i.i.us ], [ 0, %entry.split ]
  %29 = getelementptr inbounds nuw [4 x i8], ptr %.fca.1.extract.i.i.i, i64 %indvars.iv.i.i.us
  %30 = load i32, ptr %29, align 4, !tbaa !11
  %31 = icmp ne i32 %30, 0
  %32 = trunc nuw nsw i64 %indvars.iv.i.i.us to i32
  %33 = sub i32 11, %32
  %34 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %33, i1 false)
  %35 = tail call i32 @llvm.abs.i32(i32 %30, i1 false)
  %36 = icmp ne i32 %34, %35
  %brmerge.not.i.i.us = select i1 %31, i1 %36, i1 false
  br i1 %brmerge.not.i.i.us, label %loop.header.i.i.us, label %merge15.us6

loop.header.i.i.us:                               ; preds = %tailrec.else.9.i.i.us
  %indvars.iv.next.i.i.us = add nuw nsw i64 %indvars.iv.i.i.us, 1
  %exitcond.not.i.i.us = icmp eq i64 %indvars.iv.next.i.i.us, %wide.trip.count.i.i
  br i1 %exitcond.not.i.i.us, label %then13.us, label %tailrec.else.9.i.i.us

then13.us:                                        ; preds = %loop.header.i.i.us
  store i32 0, ptr %2, align 4, !tbaa !11
  br label %merge15.us6

merge15.us6:                                      ; preds = %tailrec.else.9.i.i.us, %then13.us
  %37 = phi i32 [ 1, %then13.us ], [ 0, %tailrec.else.9.i.i.us ]
  br label %tailrec.else.9.i.i.us.1

tailrec.else.9.i.i.us.1:                          ; preds = %loop.header.i.i.us.1, %merge15.us6
  %indvars.iv.i.i.us.1 = phi i64 [ 0, %merge15.us6 ], [ %indvars.iv.next.i.i.us.1, %loop.header.i.i.us.1 ]
  %38 = getelementptr inbounds nuw [4 x i8], ptr %.fca.1.extract.i.i.i, i64 %indvars.iv.i.i.us.1
  %39 = load i32, ptr %38, align 4, !tbaa !11
  %40 = icmp ne i32 %39, 1
  %41 = trunc nuw nsw i64 %indvars.iv.i.i.us.1 to i32
  %42 = sub i32 11, %41
  %43 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %42, i1 false)
  %44 = sub i32 1, %39
  %45 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %44, i1 false)
  %46 = icmp ne i32 %43, %45
  %brmerge.not.i.i.us.1 = select i1 %40, i1 %46, i1 false
  br i1 %brmerge.not.i.i.us.1, label %loop.header.i.i.us.1, label %merge15.us6.1

loop.header.i.i.us.1:                             ; preds = %tailrec.else.9.i.i.us.1
  %indvars.iv.next.i.i.us.1 = add nuw nsw i64 %indvars.iv.i.i.us.1, 1
  %exitcond.not.i.i.us.1 = icmp eq i64 %indvars.iv.next.i.i.us.1, %wide.trip.count.i.i
  br i1 %exitcond.not.i.i.us.1, label %then13.us.1, label %tailrec.else.9.i.i.us.1

then13.us.1:                                      ; preds = %loop.header.i.i.us.1
  store i32 1, ptr %2, align 4, !tbaa !11
  br label %merge15.us6.1

merge15.us6.1:                                    ; preds = %tailrec.else.9.i.i.us.1, %then13.us.1
  %47 = phi i32 [ 1, %then13.us.1 ], [ 0, %tailrec.else.9.i.i.us.1 ]
  %48 = add nuw nsw i32 %47, %37
  br label %tailrec.else.9.i.i.us.2

tailrec.else.9.i.i.us.2:                          ; preds = %loop.header.i.i.us.2, %merge15.us6.1
  %indvars.iv.i.i.us.2 = phi i64 [ 0, %merge15.us6.1 ], [ %indvars.iv.next.i.i.us.2, %loop.header.i.i.us.2 ]
  %49 = getelementptr inbounds nuw [4 x i8], ptr %.fca.1.extract.i.i.i, i64 %indvars.iv.i.i.us.2
  %50 = load i32, ptr %49, align 4, !tbaa !11
  %51 = icmp ne i32 %50, 2
  %52 = trunc nuw nsw i64 %indvars.iv.i.i.us.2 to i32
  %53 = sub i32 11, %52
  %54 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %53, i1 false)
  %55 = sub i32 2, %50
  %56 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %55, i1 false)
  %57 = icmp ne i32 %54, %56
  %brmerge.not.i.i.us.2 = select i1 %51, i1 %57, i1 false
  br i1 %brmerge.not.i.i.us.2, label %loop.header.i.i.us.2, label %merge15.us6.2

loop.header.i.i.us.2:                             ; preds = %tailrec.else.9.i.i.us.2
  %indvars.iv.next.i.i.us.2 = add nuw nsw i64 %indvars.iv.i.i.us.2, 1
  %exitcond.not.i.i.us.2 = icmp eq i64 %indvars.iv.next.i.i.us.2, %wide.trip.count.i.i
  br i1 %exitcond.not.i.i.us.2, label %then13.us.2, label %tailrec.else.9.i.i.us.2

then13.us.2:                                      ; preds = %loop.header.i.i.us.2
  store i32 2, ptr %2, align 4, !tbaa !11
  br label %merge15.us6.2

merge15.us6.2:                                    ; preds = %tailrec.else.9.i.i.us.2, %then13.us.2
  %58 = phi i32 [ 1, %then13.us.2 ], [ 0, %tailrec.else.9.i.i.us.2 ]
  %59 = add nuw nsw i32 %58, %48
  br label %tailrec.else.9.i.i.us.3

tailrec.else.9.i.i.us.3:                          ; preds = %loop.header.i.i.us.3, %merge15.us6.2
  %indvars.iv.i.i.us.3 = phi i64 [ 0, %merge15.us6.2 ], [ %indvars.iv.next.i.i.us.3, %loop.header.i.i.us.3 ]
  %60 = getelementptr inbounds nuw [4 x i8], ptr %.fca.1.extract.i.i.i, i64 %indvars.iv.i.i.us.3
  %61 = load i32, ptr %60, align 4, !tbaa !11
  %62 = icmp ne i32 %61, 3
  %63 = trunc nuw nsw i64 %indvars.iv.i.i.us.3 to i32
  %64 = sub i32 11, %63
  %65 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %64, i1 false)
  %66 = sub i32 3, %61
  %67 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %66, i1 false)
  %68 = icmp ne i32 %65, %67
  %brmerge.not.i.i.us.3 = select i1 %62, i1 %68, i1 false
  br i1 %brmerge.not.i.i.us.3, label %loop.header.i.i.us.3, label %merge15.us6.3

loop.header.i.i.us.3:                             ; preds = %tailrec.else.9.i.i.us.3
  %indvars.iv.next.i.i.us.3 = add nuw nsw i64 %indvars.iv.i.i.us.3, 1
  %exitcond.not.i.i.us.3 = icmp eq i64 %indvars.iv.next.i.i.us.3, %wide.trip.count.i.i
  br i1 %exitcond.not.i.i.us.3, label %then13.us.3, label %tailrec.else.9.i.i.us.3

then13.us.3:                                      ; preds = %loop.header.i.i.us.3
  store i32 3, ptr %2, align 4, !tbaa !11
  br label %merge15.us6.3

merge15.us6.3:                                    ; preds = %tailrec.else.9.i.i.us.3, %then13.us.3
  %69 = phi i32 [ 1, %then13.us.3 ], [ 0, %tailrec.else.9.i.i.us.3 ]
  %70 = add nuw nsw i32 %69, %59
  br label %tailrec.else.9.i.i.us.4

tailrec.else.9.i.i.us.4:                          ; preds = %loop.header.i.i.us.4, %merge15.us6.3
  %indvars.iv.i.i.us.4 = phi i64 [ 0, %merge15.us6.3 ], [ %indvars.iv.next.i.i.us.4, %loop.header.i.i.us.4 ]
  %71 = getelementptr inbounds nuw [4 x i8], ptr %.fca.1.extract.i.i.i, i64 %indvars.iv.i.i.us.4
  %72 = load i32, ptr %71, align 4, !tbaa !11
  %73 = icmp ne i32 %72, 4
  %74 = trunc nuw nsw i64 %indvars.iv.i.i.us.4 to i32
  %75 = sub i32 11, %74
  %76 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %75, i1 false)
  %77 = sub i32 4, %72
  %78 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %77, i1 false)
  %79 = icmp ne i32 %76, %78
  %brmerge.not.i.i.us.4 = select i1 %73, i1 %79, i1 false
  br i1 %brmerge.not.i.i.us.4, label %loop.header.i.i.us.4, label %merge15.us6.4

loop.header.i.i.us.4:                             ; preds = %tailrec.else.9.i.i.us.4
  %indvars.iv.next.i.i.us.4 = add nuw nsw i64 %indvars.iv.i.i.us.4, 1
  %exitcond.not.i.i.us.4 = icmp eq i64 %indvars.iv.next.i.i.us.4, %wide.trip.count.i.i
  br i1 %exitcond.not.i.i.us.4, label %then13.us.4, label %tailrec.else.9.i.i.us.4

then13.us.4:                                      ; preds = %loop.header.i.i.us.4
  store i32 4, ptr %2, align 4, !tbaa !11
  br label %merge15.us6.4

merge15.us6.4:                                    ; preds = %tailrec.else.9.i.i.us.4, %then13.us.4
  %80 = phi i32 [ 1, %then13.us.4 ], [ 0, %tailrec.else.9.i.i.us.4 ]
  %81 = add nuw nsw i32 %80, %70
  br label %tailrec.else.9.i.i.us.5

tailrec.else.9.i.i.us.5:                          ; preds = %loop.header.i.i.us.5, %merge15.us6.4
  %indvars.iv.i.i.us.5 = phi i64 [ 0, %merge15.us6.4 ], [ %indvars.iv.next.i.i.us.5, %loop.header.i.i.us.5 ]
  %82 = getelementptr inbounds nuw [4 x i8], ptr %.fca.1.extract.i.i.i, i64 %indvars.iv.i.i.us.5
  %83 = load i32, ptr %82, align 4, !tbaa !11
  %84 = icmp ne i32 %83, 5
  %85 = trunc nuw nsw i64 %indvars.iv.i.i.us.5 to i32
  %86 = sub i32 11, %85
  %87 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %86, i1 false)
  %88 = sub i32 5, %83
  %89 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %88, i1 false)
  %90 = icmp ne i32 %87, %89
  %brmerge.not.i.i.us.5 = select i1 %84, i1 %90, i1 false
  br i1 %brmerge.not.i.i.us.5, label %loop.header.i.i.us.5, label %merge15.us6.5

loop.header.i.i.us.5:                             ; preds = %tailrec.else.9.i.i.us.5
  %indvars.iv.next.i.i.us.5 = add nuw nsw i64 %indvars.iv.i.i.us.5, 1
  %exitcond.not.i.i.us.5 = icmp eq i64 %indvars.iv.next.i.i.us.5, %wide.trip.count.i.i
  br i1 %exitcond.not.i.i.us.5, label %then13.us.5, label %tailrec.else.9.i.i.us.5

then13.us.5:                                      ; preds = %loop.header.i.i.us.5
  store i32 5, ptr %2, align 4, !tbaa !11
  br label %merge15.us6.5

merge15.us6.5:                                    ; preds = %tailrec.else.9.i.i.us.5, %then13.us.5
  %91 = phi i32 [ 1, %then13.us.5 ], [ 0, %tailrec.else.9.i.i.us.5 ]
  %92 = add nuw nsw i32 %91, %81
  br label %tailrec.else.9.i.i.us.6

tailrec.else.9.i.i.us.6:                          ; preds = %loop.header.i.i.us.6, %merge15.us6.5
  %indvars.iv.i.i.us.6 = phi i64 [ 0, %merge15.us6.5 ], [ %indvars.iv.next.i.i.us.6, %loop.header.i.i.us.6 ]
  %93 = getelementptr inbounds nuw [4 x i8], ptr %.fca.1.extract.i.i.i, i64 %indvars.iv.i.i.us.6
  %94 = load i32, ptr %93, align 4, !tbaa !11
  %95 = icmp ne i32 %94, 6
  %96 = trunc nuw nsw i64 %indvars.iv.i.i.us.6 to i32
  %97 = sub i32 11, %96
  %98 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %97, i1 false)
  %99 = sub i32 6, %94
  %100 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %99, i1 false)
  %101 = icmp ne i32 %98, %100
  %brmerge.not.i.i.us.6 = select i1 %95, i1 %101, i1 false
  br i1 %brmerge.not.i.i.us.6, label %loop.header.i.i.us.6, label %merge15.us6.6

loop.header.i.i.us.6:                             ; preds = %tailrec.else.9.i.i.us.6
  %indvars.iv.next.i.i.us.6 = add nuw nsw i64 %indvars.iv.i.i.us.6, 1
  %exitcond.not.i.i.us.6 = icmp eq i64 %indvars.iv.next.i.i.us.6, %wide.trip.count.i.i
  br i1 %exitcond.not.i.i.us.6, label %then13.us.6, label %tailrec.else.9.i.i.us.6

then13.us.6:                                      ; preds = %loop.header.i.i.us.6
  store i32 6, ptr %2, align 4, !tbaa !11
  br label %merge15.us6.6

merge15.us6.6:                                    ; preds = %tailrec.else.9.i.i.us.6, %then13.us.6
  %102 = phi i32 [ 1, %then13.us.6 ], [ 0, %tailrec.else.9.i.i.us.6 ]
  %103 = add nuw nsw i32 %102, %92
  br label %tailrec.else.9.i.i.us.7

tailrec.else.9.i.i.us.7:                          ; preds = %loop.header.i.i.us.7, %merge15.us6.6
  %indvars.iv.i.i.us.7 = phi i64 [ 0, %merge15.us6.6 ], [ %indvars.iv.next.i.i.us.7, %loop.header.i.i.us.7 ]
  %104 = getelementptr inbounds nuw [4 x i8], ptr %.fca.1.extract.i.i.i, i64 %indvars.iv.i.i.us.7
  %105 = load i32, ptr %104, align 4, !tbaa !11
  %106 = icmp ne i32 %105, 7
  %107 = trunc nuw nsw i64 %indvars.iv.i.i.us.7 to i32
  %108 = sub i32 11, %107
  %109 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %108, i1 false)
  %110 = sub i32 7, %105
  %111 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %110, i1 false)
  %112 = icmp ne i32 %109, %111
  %brmerge.not.i.i.us.7 = select i1 %106, i1 %112, i1 false
  br i1 %brmerge.not.i.i.us.7, label %loop.header.i.i.us.7, label %merge15.us6.7

loop.header.i.i.us.7:                             ; preds = %tailrec.else.9.i.i.us.7
  %indvars.iv.next.i.i.us.7 = add nuw nsw i64 %indvars.iv.i.i.us.7, 1
  %exitcond.not.i.i.us.7 = icmp eq i64 %indvars.iv.next.i.i.us.7, %wide.trip.count.i.i
  br i1 %exitcond.not.i.i.us.7, label %then13.us.7, label %tailrec.else.9.i.i.us.7

then13.us.7:                                      ; preds = %loop.header.i.i.us.7
  store i32 7, ptr %2, align 4, !tbaa !11
  br label %merge15.us6.7

merge15.us6.7:                                    ; preds = %tailrec.else.9.i.i.us.7, %then13.us.7
  %113 = phi i32 [ 1, %then13.us.7 ], [ 0, %tailrec.else.9.i.i.us.7 ]
  %114 = add nuw nsw i32 %113, %103
  br label %tailrec.else.9.i.i.us.8

tailrec.else.9.i.i.us.8:                          ; preds = %loop.header.i.i.us.8, %merge15.us6.7
  %indvars.iv.i.i.us.8 = phi i64 [ 0, %merge15.us6.7 ], [ %indvars.iv.next.i.i.us.8, %loop.header.i.i.us.8 ]
  %115 = getelementptr inbounds nuw [4 x i8], ptr %.fca.1.extract.i.i.i, i64 %indvars.iv.i.i.us.8
  %116 = load i32, ptr %115, align 4, !tbaa !11
  %117 = icmp ne i32 %116, 8
  %118 = trunc nuw nsw i64 %indvars.iv.i.i.us.8 to i32
  %119 = sub i32 11, %118
  %120 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %119, i1 false)
  %121 = sub i32 8, %116
  %122 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %121, i1 false)
  %123 = icmp ne i32 %120, %122
  %brmerge.not.i.i.us.8 = select i1 %117, i1 %123, i1 false
  br i1 %brmerge.not.i.i.us.8, label %loop.header.i.i.us.8, label %merge15.us6.8

loop.header.i.i.us.8:                             ; preds = %tailrec.else.9.i.i.us.8
  %indvars.iv.next.i.i.us.8 = add nuw nsw i64 %indvars.iv.i.i.us.8, 1
  %exitcond.not.i.i.us.8 = icmp eq i64 %indvars.iv.next.i.i.us.8, %wide.trip.count.i.i
  br i1 %exitcond.not.i.i.us.8, label %then13.us.8, label %tailrec.else.9.i.i.us.8

then13.us.8:                                      ; preds = %loop.header.i.i.us.8
  store i32 8, ptr %2, align 4, !tbaa !11
  br label %merge15.us6.8

merge15.us6.8:                                    ; preds = %tailrec.else.9.i.i.us.8, %then13.us.8
  %124 = phi i32 [ 1, %then13.us.8 ], [ 0, %tailrec.else.9.i.i.us.8 ]
  %125 = add nuw nsw i32 %124, %114
  br label %tailrec.else.9.i.i.us.9

tailrec.else.9.i.i.us.9:                          ; preds = %loop.header.i.i.us.9, %merge15.us6.8
  %indvars.iv.i.i.us.9 = phi i64 [ 0, %merge15.us6.8 ], [ %indvars.iv.next.i.i.us.9, %loop.header.i.i.us.9 ]
  %126 = getelementptr inbounds nuw [4 x i8], ptr %.fca.1.extract.i.i.i, i64 %indvars.iv.i.i.us.9
  %127 = load i32, ptr %126, align 4, !tbaa !11
  %128 = icmp ne i32 %127, 9
  %129 = trunc nuw nsw i64 %indvars.iv.i.i.us.9 to i32
  %130 = sub i32 11, %129
  %131 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %130, i1 false)
  %132 = sub i32 9, %127
  %133 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %132, i1 false)
  %134 = icmp ne i32 %131, %133
  %brmerge.not.i.i.us.9 = select i1 %128, i1 %134, i1 false
  br i1 %brmerge.not.i.i.us.9, label %loop.header.i.i.us.9, label %merge15.us6.9

loop.header.i.i.us.9:                             ; preds = %tailrec.else.9.i.i.us.9
  %indvars.iv.next.i.i.us.9 = add nuw nsw i64 %indvars.iv.i.i.us.9, 1
  %exitcond.not.i.i.us.9 = icmp eq i64 %indvars.iv.next.i.i.us.9, %wide.trip.count.i.i
  br i1 %exitcond.not.i.i.us.9, label %then13.us.9, label %tailrec.else.9.i.i.us.9

then13.us.9:                                      ; preds = %loop.header.i.i.us.9
  store i32 9, ptr %2, align 4, !tbaa !11
  br label %merge15.us6.9

merge15.us6.9:                                    ; preds = %tailrec.else.9.i.i.us.9, %then13.us.9
  %135 = phi i32 [ 1, %then13.us.9 ], [ 0, %tailrec.else.9.i.i.us.9 ]
  %136 = add nuw nsw i32 %135, %125
  br label %tailrec.else.9.i.i.us.10

tailrec.else.9.i.i.us.10:                         ; preds = %loop.header.i.i.us.10, %merge15.us6.9
  %indvars.iv.i.i.us.10 = phi i64 [ 0, %merge15.us6.9 ], [ %indvars.iv.next.i.i.us.10, %loop.header.i.i.us.10 ]
  %137 = getelementptr inbounds nuw [4 x i8], ptr %.fca.1.extract.i.i.i, i64 %indvars.iv.i.i.us.10
  %138 = load i32, ptr %137, align 4, !tbaa !11
  %139 = icmp ne i32 %138, 10
  %140 = trunc nuw nsw i64 %indvars.iv.i.i.us.10 to i32
  %141 = sub i32 11, %140
  %142 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %141, i1 false)
  %143 = sub i32 10, %138
  %144 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %143, i1 false)
  %145 = icmp ne i32 %142, %144
  %brmerge.not.i.i.us.10 = select i1 %139, i1 %145, i1 false
  br i1 %brmerge.not.i.i.us.10, label %loop.header.i.i.us.10, label %merge15.us6.10

loop.header.i.i.us.10:                            ; preds = %tailrec.else.9.i.i.us.10
  %indvars.iv.next.i.i.us.10 = add nuw nsw i64 %indvars.iv.i.i.us.10, 1
  %exitcond.not.i.i.us.10 = icmp eq i64 %indvars.iv.next.i.i.us.10, %wide.trip.count.i.i
  br i1 %exitcond.not.i.i.us.10, label %then13.us.10, label %tailrec.else.9.i.i.us.10

then13.us.10:                                     ; preds = %loop.header.i.i.us.10
  store i32 10, ptr %2, align 4, !tbaa !11
  br label %merge15.us6.10

merge15.us6.10:                                   ; preds = %tailrec.else.9.i.i.us.10, %then13.us.10
  %146 = phi i32 [ 1, %then13.us.10 ], [ 0, %tailrec.else.9.i.i.us.10 ]
  %147 = add nuw nsw i32 %146, %136
  br label %tailrec.else.9.i.i.us.11

tailrec.else.9.i.i.us.11:                         ; preds = %loop.header.i.i.us.11, %merge15.us6.10
  %indvars.iv.i.i.us.11 = phi i64 [ 0, %merge15.us6.10 ], [ %indvars.iv.next.i.i.us.11, %loop.header.i.i.us.11 ]
  %148 = getelementptr inbounds nuw [4 x i8], ptr %.fca.1.extract.i.i.i, i64 %indvars.iv.i.i.us.11
  %149 = load i32, ptr %148, align 4, !tbaa !11
  %150 = icmp ne i32 %149, 11
  %151 = trunc nuw nsw i64 %indvars.iv.i.i.us.11 to i32
  %152 = sub i32 11, %151
  %153 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %152, i1 false)
  %154 = sub i32 11, %149
  %155 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %154, i1 false)
  %156 = icmp ne i32 %153, %155
  %brmerge.not.i.i.us.11 = select i1 %150, i1 %156, i1 false
  br i1 %brmerge.not.i.i.us.11, label %loop.header.i.i.us.11, label %merge15.us6.11

loop.header.i.i.us.11:                            ; preds = %tailrec.else.9.i.i.us.11
  %indvars.iv.next.i.i.us.11 = add nuw nsw i64 %indvars.iv.i.i.us.11, 1
  %exitcond.not.i.i.us.11 = icmp eq i64 %indvars.iv.next.i.i.us.11, %wide.trip.count.i.i
  br i1 %exitcond.not.i.i.us.11, label %then13.us.11, label %tailrec.else.9.i.i.us.11

then13.us.11:                                     ; preds = %loop.header.i.i.us.11
  store i32 11, ptr %2, align 4, !tbaa !11
  br label %merge15.us6.11

merge15.us6.11:                                   ; preds = %tailrec.else.9.i.i.us.11, %then13.us.11
  %157 = phi i32 [ 1, %then13.us.11 ], [ 0, %tailrec.else.9.i.i.us.11 ]
  %158 = add nuw nsw i32 %157, %147
  br label %tailrec.then.11

tailrec.then.11:                                  ; preds = %merge15.11, %merge15.us6.11
  %.us-phi = phi i32 [ %158, %merge15.us6.11 ], [ %300, %merge15.11 ]
  %accumulator.ret.tr = add i32 %accumulator.tr, %.us-phi
  ret i32 %accumulator.ret.tr

loop.header.i.i:                                  ; preds = %tailrec.else.9.i.i
  %indvars.iv.next.i.i = add nuw nsw i64 %indvars.iv.i.i, 1
  %exitcond.not.i.i = icmp eq i64 %indvars.iv.next.i.i, %wide.trip.count.i.i
  br i1 %exitcond.not.i.i, label %then13, label %tailrec.else.9.i.i

tailrec.else.9.i.i:                               ; preds = %entry.split, %loop.header.i.i
  %indvars.iv.i.i = phi i64 [ %indvars.iv.next.i.i, %loop.header.i.i ], [ 0, %entry.split ]
  %159 = getelementptr inbounds nuw [4 x i8], ptr %.fca.1.extract.i.i.i, i64 %indvars.iv.i.i
  %160 = load i32, ptr %159, align 4, !tbaa !11
  %161 = icmp ne i32 %160, 0
  %162 = trunc nuw nsw i64 %indvars.iv.i.i to i32
  %163 = sub i32 %.fr9, %162
  %164 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %163, i1 false)
  %165 = tail call i32 @llvm.abs.i32(i32 %160, i1 false)
  %166 = icmp ne i32 %164, %165
  %brmerge.not.i.i = select i1 %161, i1 %166, i1 false
  br i1 %brmerge.not.i.i, label %loop.header.i.i, label %merge15

then13:                                           ; preds = %loop.header.i.i
  store i32 0, ptr %2, align 4, !tbaa !11
  %167 = tail call fastcc i32 @nqueens_solve_cols(%struct.IntArray %0, i32 %3)
  br label %merge15

merge15:                                          ; preds = %tailrec.else.9.i.i, %then13
  %168 = phi i32 [ %167, %then13 ], [ 0, %tailrec.else.9.i.i ]
  br label %tailrec.else.9.i.i.1

tailrec.else.9.i.i.1:                             ; preds = %loop.header.i.i.1, %merge15
  %indvars.iv.i.i.1 = phi i64 [ 0, %merge15 ], [ %indvars.iv.next.i.i.1, %loop.header.i.i.1 ]
  %169 = getelementptr inbounds nuw [4 x i8], ptr %.fca.1.extract.i.i.i, i64 %indvars.iv.i.i.1
  %170 = load i32, ptr %169, align 4, !tbaa !11
  %171 = icmp ne i32 %170, 1
  %172 = trunc nuw nsw i64 %indvars.iv.i.i.1 to i32
  %173 = sub i32 %.fr9, %172
  %174 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %173, i1 false)
  %175 = sub i32 1, %170
  %176 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %175, i1 false)
  %177 = icmp ne i32 %174, %176
  %brmerge.not.i.i.1 = select i1 %171, i1 %177, i1 false
  br i1 %brmerge.not.i.i.1, label %loop.header.i.i.1, label %merge15.1

loop.header.i.i.1:                                ; preds = %tailrec.else.9.i.i.1
  %indvars.iv.next.i.i.1 = add nuw nsw i64 %indvars.iv.i.i.1, 1
  %exitcond.not.i.i.1 = icmp eq i64 %indvars.iv.next.i.i.1, %wide.trip.count.i.i
  br i1 %exitcond.not.i.i.1, label %then13.1, label %tailrec.else.9.i.i.1

then13.1:                                         ; preds = %loop.header.i.i.1
  store i32 1, ptr %2, align 4, !tbaa !11
  %178 = tail call fastcc i32 @nqueens_solve_cols(%struct.IntArray %0, i32 %3)
  br label %merge15.1

merge15.1:                                        ; preds = %tailrec.else.9.i.i.1, %then13.1
  %179 = phi i32 [ %178, %then13.1 ], [ 0, %tailrec.else.9.i.i.1 ]
  %180 = add nsw i32 %179, %168
  br label %tailrec.else.9.i.i.2

tailrec.else.9.i.i.2:                             ; preds = %loop.header.i.i.2, %merge15.1
  %indvars.iv.i.i.2 = phi i64 [ 0, %merge15.1 ], [ %indvars.iv.next.i.i.2, %loop.header.i.i.2 ]
  %181 = getelementptr inbounds nuw [4 x i8], ptr %.fca.1.extract.i.i.i, i64 %indvars.iv.i.i.2
  %182 = load i32, ptr %181, align 4, !tbaa !11
  %183 = icmp ne i32 %182, 2
  %184 = trunc nuw nsw i64 %indvars.iv.i.i.2 to i32
  %185 = sub i32 %.fr9, %184
  %186 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %185, i1 false)
  %187 = sub i32 2, %182
  %188 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %187, i1 false)
  %189 = icmp ne i32 %186, %188
  %brmerge.not.i.i.2 = select i1 %183, i1 %189, i1 false
  br i1 %brmerge.not.i.i.2, label %loop.header.i.i.2, label %merge15.2

loop.header.i.i.2:                                ; preds = %tailrec.else.9.i.i.2
  %indvars.iv.next.i.i.2 = add nuw nsw i64 %indvars.iv.i.i.2, 1
  %exitcond.not.i.i.2 = icmp eq i64 %indvars.iv.next.i.i.2, %wide.trip.count.i.i
  br i1 %exitcond.not.i.i.2, label %then13.2, label %tailrec.else.9.i.i.2

then13.2:                                         ; preds = %loop.header.i.i.2
  store i32 2, ptr %2, align 4, !tbaa !11
  %190 = tail call fastcc i32 @nqueens_solve_cols(%struct.IntArray %0, i32 %3)
  br label %merge15.2

merge15.2:                                        ; preds = %tailrec.else.9.i.i.2, %then13.2
  %191 = phi i32 [ %190, %then13.2 ], [ 0, %tailrec.else.9.i.i.2 ]
  %192 = add nsw i32 %191, %180
  br label %tailrec.else.9.i.i.3

tailrec.else.9.i.i.3:                             ; preds = %loop.header.i.i.3, %merge15.2
  %indvars.iv.i.i.3 = phi i64 [ 0, %merge15.2 ], [ %indvars.iv.next.i.i.3, %loop.header.i.i.3 ]
  %193 = getelementptr inbounds nuw [4 x i8], ptr %.fca.1.extract.i.i.i, i64 %indvars.iv.i.i.3
  %194 = load i32, ptr %193, align 4, !tbaa !11
  %195 = icmp ne i32 %194, 3
  %196 = trunc nuw nsw i64 %indvars.iv.i.i.3 to i32
  %197 = sub i32 %.fr9, %196
  %198 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %197, i1 false)
  %199 = sub i32 3, %194
  %200 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %199, i1 false)
  %201 = icmp ne i32 %198, %200
  %brmerge.not.i.i.3 = select i1 %195, i1 %201, i1 false
  br i1 %brmerge.not.i.i.3, label %loop.header.i.i.3, label %merge15.3

loop.header.i.i.3:                                ; preds = %tailrec.else.9.i.i.3
  %indvars.iv.next.i.i.3 = add nuw nsw i64 %indvars.iv.i.i.3, 1
  %exitcond.not.i.i.3 = icmp eq i64 %indvars.iv.next.i.i.3, %wide.trip.count.i.i
  br i1 %exitcond.not.i.i.3, label %then13.3, label %tailrec.else.9.i.i.3

then13.3:                                         ; preds = %loop.header.i.i.3
  store i32 3, ptr %2, align 4, !tbaa !11
  %202 = tail call fastcc i32 @nqueens_solve_cols(%struct.IntArray %0, i32 %3)
  br label %merge15.3

merge15.3:                                        ; preds = %tailrec.else.9.i.i.3, %then13.3
  %203 = phi i32 [ %202, %then13.3 ], [ 0, %tailrec.else.9.i.i.3 ]
  %204 = add nsw i32 %203, %192
  br label %tailrec.else.9.i.i.4

tailrec.else.9.i.i.4:                             ; preds = %loop.header.i.i.4, %merge15.3
  %indvars.iv.i.i.4 = phi i64 [ 0, %merge15.3 ], [ %indvars.iv.next.i.i.4, %loop.header.i.i.4 ]
  %205 = getelementptr inbounds nuw [4 x i8], ptr %.fca.1.extract.i.i.i, i64 %indvars.iv.i.i.4
  %206 = load i32, ptr %205, align 4, !tbaa !11
  %207 = icmp ne i32 %206, 4
  %208 = trunc nuw nsw i64 %indvars.iv.i.i.4 to i32
  %209 = sub i32 %.fr9, %208
  %210 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %209, i1 false)
  %211 = sub i32 4, %206
  %212 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %211, i1 false)
  %213 = icmp ne i32 %210, %212
  %brmerge.not.i.i.4 = select i1 %207, i1 %213, i1 false
  br i1 %brmerge.not.i.i.4, label %loop.header.i.i.4, label %merge15.4

loop.header.i.i.4:                                ; preds = %tailrec.else.9.i.i.4
  %indvars.iv.next.i.i.4 = add nuw nsw i64 %indvars.iv.i.i.4, 1
  %exitcond.not.i.i.4 = icmp eq i64 %indvars.iv.next.i.i.4, %wide.trip.count.i.i
  br i1 %exitcond.not.i.i.4, label %then13.4, label %tailrec.else.9.i.i.4

then13.4:                                         ; preds = %loop.header.i.i.4
  store i32 4, ptr %2, align 4, !tbaa !11
  %214 = tail call fastcc i32 @nqueens_solve_cols(%struct.IntArray %0, i32 %3)
  br label %merge15.4

merge15.4:                                        ; preds = %tailrec.else.9.i.i.4, %then13.4
  %215 = phi i32 [ %214, %then13.4 ], [ 0, %tailrec.else.9.i.i.4 ]
  %216 = add nsw i32 %215, %204
  br label %tailrec.else.9.i.i.5

tailrec.else.9.i.i.5:                             ; preds = %loop.header.i.i.5, %merge15.4
  %indvars.iv.i.i.5 = phi i64 [ 0, %merge15.4 ], [ %indvars.iv.next.i.i.5, %loop.header.i.i.5 ]
  %217 = getelementptr inbounds nuw [4 x i8], ptr %.fca.1.extract.i.i.i, i64 %indvars.iv.i.i.5
  %218 = load i32, ptr %217, align 4, !tbaa !11
  %219 = icmp ne i32 %218, 5
  %220 = trunc nuw nsw i64 %indvars.iv.i.i.5 to i32
  %221 = sub i32 %.fr9, %220
  %222 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %221, i1 false)
  %223 = sub i32 5, %218
  %224 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %223, i1 false)
  %225 = icmp ne i32 %222, %224
  %brmerge.not.i.i.5 = select i1 %219, i1 %225, i1 false
  br i1 %brmerge.not.i.i.5, label %loop.header.i.i.5, label %merge15.5

loop.header.i.i.5:                                ; preds = %tailrec.else.9.i.i.5
  %indvars.iv.next.i.i.5 = add nuw nsw i64 %indvars.iv.i.i.5, 1
  %exitcond.not.i.i.5 = icmp eq i64 %indvars.iv.next.i.i.5, %wide.trip.count.i.i
  br i1 %exitcond.not.i.i.5, label %then13.5, label %tailrec.else.9.i.i.5

then13.5:                                         ; preds = %loop.header.i.i.5
  store i32 5, ptr %2, align 4, !tbaa !11
  %226 = tail call fastcc i32 @nqueens_solve_cols(%struct.IntArray %0, i32 %3)
  br label %merge15.5

merge15.5:                                        ; preds = %tailrec.else.9.i.i.5, %then13.5
  %227 = phi i32 [ %226, %then13.5 ], [ 0, %tailrec.else.9.i.i.5 ]
  %228 = add nsw i32 %227, %216
  br label %tailrec.else.9.i.i.6

tailrec.else.9.i.i.6:                             ; preds = %loop.header.i.i.6, %merge15.5
  %indvars.iv.i.i.6 = phi i64 [ 0, %merge15.5 ], [ %indvars.iv.next.i.i.6, %loop.header.i.i.6 ]
  %229 = getelementptr inbounds nuw [4 x i8], ptr %.fca.1.extract.i.i.i, i64 %indvars.iv.i.i.6
  %230 = load i32, ptr %229, align 4, !tbaa !11
  %231 = icmp ne i32 %230, 6
  %232 = trunc nuw nsw i64 %indvars.iv.i.i.6 to i32
  %233 = sub i32 %.fr9, %232
  %234 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %233, i1 false)
  %235 = sub i32 6, %230
  %236 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %235, i1 false)
  %237 = icmp ne i32 %234, %236
  %brmerge.not.i.i.6 = select i1 %231, i1 %237, i1 false
  br i1 %brmerge.not.i.i.6, label %loop.header.i.i.6, label %merge15.6

loop.header.i.i.6:                                ; preds = %tailrec.else.9.i.i.6
  %indvars.iv.next.i.i.6 = add nuw nsw i64 %indvars.iv.i.i.6, 1
  %exitcond.not.i.i.6 = icmp eq i64 %indvars.iv.next.i.i.6, %wide.trip.count.i.i
  br i1 %exitcond.not.i.i.6, label %then13.6, label %tailrec.else.9.i.i.6

then13.6:                                         ; preds = %loop.header.i.i.6
  store i32 6, ptr %2, align 4, !tbaa !11
  %238 = tail call fastcc i32 @nqueens_solve_cols(%struct.IntArray %0, i32 %3)
  br label %merge15.6

merge15.6:                                        ; preds = %tailrec.else.9.i.i.6, %then13.6
  %239 = phi i32 [ %238, %then13.6 ], [ 0, %tailrec.else.9.i.i.6 ]
  %240 = add nsw i32 %239, %228
  br label %tailrec.else.9.i.i.7

tailrec.else.9.i.i.7:                             ; preds = %loop.header.i.i.7, %merge15.6
  %indvars.iv.i.i.7 = phi i64 [ 0, %merge15.6 ], [ %indvars.iv.next.i.i.7, %loop.header.i.i.7 ]
  %241 = getelementptr inbounds nuw [4 x i8], ptr %.fca.1.extract.i.i.i, i64 %indvars.iv.i.i.7
  %242 = load i32, ptr %241, align 4, !tbaa !11
  %243 = icmp ne i32 %242, 7
  %244 = trunc nuw nsw i64 %indvars.iv.i.i.7 to i32
  %245 = sub i32 %.fr9, %244
  %246 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %245, i1 false)
  %247 = sub i32 7, %242
  %248 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %247, i1 false)
  %249 = icmp ne i32 %246, %248
  %brmerge.not.i.i.7 = select i1 %243, i1 %249, i1 false
  br i1 %brmerge.not.i.i.7, label %loop.header.i.i.7, label %merge15.7

loop.header.i.i.7:                                ; preds = %tailrec.else.9.i.i.7
  %indvars.iv.next.i.i.7 = add nuw nsw i64 %indvars.iv.i.i.7, 1
  %exitcond.not.i.i.7 = icmp eq i64 %indvars.iv.next.i.i.7, %wide.trip.count.i.i
  br i1 %exitcond.not.i.i.7, label %then13.7, label %tailrec.else.9.i.i.7

then13.7:                                         ; preds = %loop.header.i.i.7
  store i32 7, ptr %2, align 4, !tbaa !11
  %250 = tail call fastcc i32 @nqueens_solve_cols(%struct.IntArray %0, i32 %3)
  br label %merge15.7

merge15.7:                                        ; preds = %tailrec.else.9.i.i.7, %then13.7
  %251 = phi i32 [ %250, %then13.7 ], [ 0, %tailrec.else.9.i.i.7 ]
  %252 = add nsw i32 %251, %240
  br label %tailrec.else.9.i.i.8

tailrec.else.9.i.i.8:                             ; preds = %loop.header.i.i.8, %merge15.7
  %indvars.iv.i.i.8 = phi i64 [ 0, %merge15.7 ], [ %indvars.iv.next.i.i.8, %loop.header.i.i.8 ]
  %253 = getelementptr inbounds nuw [4 x i8], ptr %.fca.1.extract.i.i.i, i64 %indvars.iv.i.i.8
  %254 = load i32, ptr %253, align 4, !tbaa !11
  %255 = icmp ne i32 %254, 8
  %256 = trunc nuw nsw i64 %indvars.iv.i.i.8 to i32
  %257 = sub i32 %.fr9, %256
  %258 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %257, i1 false)
  %259 = sub i32 8, %254
  %260 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %259, i1 false)
  %261 = icmp ne i32 %258, %260
  %brmerge.not.i.i.8 = select i1 %255, i1 %261, i1 false
  br i1 %brmerge.not.i.i.8, label %loop.header.i.i.8, label %merge15.8

loop.header.i.i.8:                                ; preds = %tailrec.else.9.i.i.8
  %indvars.iv.next.i.i.8 = add nuw nsw i64 %indvars.iv.i.i.8, 1
  %exitcond.not.i.i.8 = icmp eq i64 %indvars.iv.next.i.i.8, %wide.trip.count.i.i
  br i1 %exitcond.not.i.i.8, label %then13.8, label %tailrec.else.9.i.i.8

then13.8:                                         ; preds = %loop.header.i.i.8
  store i32 8, ptr %2, align 4, !tbaa !11
  %262 = tail call fastcc i32 @nqueens_solve_cols(%struct.IntArray %0, i32 %3)
  br label %merge15.8

merge15.8:                                        ; preds = %tailrec.else.9.i.i.8, %then13.8
  %263 = phi i32 [ %262, %then13.8 ], [ 0, %tailrec.else.9.i.i.8 ]
  %264 = add nsw i32 %263, %252
  br label %tailrec.else.9.i.i.9

tailrec.else.9.i.i.9:                             ; preds = %loop.header.i.i.9, %merge15.8
  %indvars.iv.i.i.9 = phi i64 [ 0, %merge15.8 ], [ %indvars.iv.next.i.i.9, %loop.header.i.i.9 ]
  %265 = getelementptr inbounds nuw [4 x i8], ptr %.fca.1.extract.i.i.i, i64 %indvars.iv.i.i.9
  %266 = load i32, ptr %265, align 4, !tbaa !11
  %267 = icmp ne i32 %266, 9
  %268 = trunc nuw nsw i64 %indvars.iv.i.i.9 to i32
  %269 = sub i32 %.fr9, %268
  %270 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %269, i1 false)
  %271 = sub i32 9, %266
  %272 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %271, i1 false)
  %273 = icmp ne i32 %270, %272
  %brmerge.not.i.i.9 = select i1 %267, i1 %273, i1 false
  br i1 %brmerge.not.i.i.9, label %loop.header.i.i.9, label %merge15.9

loop.header.i.i.9:                                ; preds = %tailrec.else.9.i.i.9
  %indvars.iv.next.i.i.9 = add nuw nsw i64 %indvars.iv.i.i.9, 1
  %exitcond.not.i.i.9 = icmp eq i64 %indvars.iv.next.i.i.9, %wide.trip.count.i.i
  br i1 %exitcond.not.i.i.9, label %then13.9, label %tailrec.else.9.i.i.9

then13.9:                                         ; preds = %loop.header.i.i.9
  store i32 9, ptr %2, align 4, !tbaa !11
  %274 = tail call fastcc i32 @nqueens_solve_cols(%struct.IntArray %0, i32 %3)
  br label %merge15.9

merge15.9:                                        ; preds = %tailrec.else.9.i.i.9, %then13.9
  %275 = phi i32 [ %274, %then13.9 ], [ 0, %tailrec.else.9.i.i.9 ]
  %276 = add nsw i32 %275, %264
  br label %tailrec.else.9.i.i.10

tailrec.else.9.i.i.10:                            ; preds = %loop.header.i.i.10, %merge15.9
  %indvars.iv.i.i.10 = phi i64 [ 0, %merge15.9 ], [ %indvars.iv.next.i.i.10, %loop.header.i.i.10 ]
  %277 = getelementptr inbounds nuw [4 x i8], ptr %.fca.1.extract.i.i.i, i64 %indvars.iv.i.i.10
  %278 = load i32, ptr %277, align 4, !tbaa !11
  %279 = icmp ne i32 %278, 10
  %280 = trunc nuw nsw i64 %indvars.iv.i.i.10 to i32
  %281 = sub i32 %.fr9, %280
  %282 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %281, i1 false)
  %283 = sub i32 10, %278
  %284 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %283, i1 false)
  %285 = icmp ne i32 %282, %284
  %brmerge.not.i.i.10 = select i1 %279, i1 %285, i1 false
  br i1 %brmerge.not.i.i.10, label %loop.header.i.i.10, label %merge15.10

loop.header.i.i.10:                               ; preds = %tailrec.else.9.i.i.10
  %indvars.iv.next.i.i.10 = add nuw nsw i64 %indvars.iv.i.i.10, 1
  %exitcond.not.i.i.10 = icmp eq i64 %indvars.iv.next.i.i.10, %wide.trip.count.i.i
  br i1 %exitcond.not.i.i.10, label %then13.10, label %tailrec.else.9.i.i.10

then13.10:                                        ; preds = %loop.header.i.i.10
  store i32 10, ptr %2, align 4, !tbaa !11
  %286 = tail call fastcc i32 @nqueens_solve_cols(%struct.IntArray %0, i32 %3)
  br label %merge15.10

merge15.10:                                       ; preds = %tailrec.else.9.i.i.10, %then13.10
  %287 = phi i32 [ %286, %then13.10 ], [ 0, %tailrec.else.9.i.i.10 ]
  %288 = add nsw i32 %287, %276
  br label %tailrec.else.9.i.i.11

tailrec.else.9.i.i.11:                            ; preds = %loop.header.i.i.11, %merge15.10
  %indvars.iv.i.i.11 = phi i64 [ 0, %merge15.10 ], [ %indvars.iv.next.i.i.11, %loop.header.i.i.11 ]
  %289 = getelementptr inbounds nuw [4 x i8], ptr %.fca.1.extract.i.i.i, i64 %indvars.iv.i.i.11
  %290 = load i32, ptr %289, align 4, !tbaa !11
  %291 = icmp ne i32 %290, 11
  %292 = trunc nuw nsw i64 %indvars.iv.i.i.11 to i32
  %293 = sub i32 %.fr9, %292
  %294 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %293, i1 false)
  %295 = sub i32 11, %290
  %296 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %295, i1 false)
  %297 = icmp ne i32 %294, %296
  %brmerge.not.i.i.11 = select i1 %291, i1 %297, i1 false
  br i1 %brmerge.not.i.i.11, label %loop.header.i.i.11, label %merge15.11

loop.header.i.i.11:                               ; preds = %tailrec.else.9.i.i.11
  %indvars.iv.next.i.i.11 = add nuw nsw i64 %indvars.iv.i.i.11, 1
  %exitcond.not.i.i.11 = icmp eq i64 %indvars.iv.next.i.i.11, %wide.trip.count.i.i
  br i1 %exitcond.not.i.i.11, label %then13.11, label %tailrec.else.9.i.i.11

then13.11:                                        ; preds = %loop.header.i.i.11
  store i32 11, ptr %2, align 4, !tbaa !11
  %298 = tail call fastcc i32 @nqueens_solve_cols(%struct.IntArray %0, i32 %3)
  br label %merge15.11

merge15.11:                                       ; preds = %tailrec.else.9.i.i.11, %then13.11
  %299 = phi i32 [ %298, %then13.11 ], [ 0, %tailrec.else.9.i.i.11 ]
  %300 = add nsw i32 %299, %288
  br label %tailrec.then.11
}

; Function Attrs: nounwind
define noundef i32 @main(i32 %0, ptr nofree readnone captures(none) %1) local_unnamed_addr #0 {
entry:
  tail call void @nqueens_main()
  tail call void @mml_sys_flush()
  ret i32 0
}

; Function Attrs: mustprogress nofree nounwind willreturn allockind("alloc,uninitialized") allocsize(0) memory(inaccessiblemem: readwrite, errnomem: write)
declare noalias noundef ptr @malloc(i64 noundef) local_unnamed_addr #2

; Function Attrs: cold noreturn nounwind ssp uwtable(sync)
define internal fastcc void @mml_panic(ptr noundef %0) unnamed_addr #3 {
  %2 = tail call i64 @"\01_write"(i32 noundef 2, ptr noundef nonnull @.str.22, i64 noundef 7) #13
  %3 = tail call i64 @strlen(ptr noundef nonnull dereferenceable(1) %0) #13
  %4 = tail call i64 @"\01_write"(i32 noundef 2, ptr noundef nonnull %0, i64 noundef %3) #13
  %5 = tail call i64 @"\01_write"(i32 noundef 2, ptr noundef nonnull @.str.1, i64 noundef 1) #13
  tail call void @abort() #14
  unreachable
}

declare i64 @"\01_write"(i32 noundef, ptr noundef, i64 noundef) local_unnamed_addr #4

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: read)
declare i64 @strlen(ptr noundef captures(none)) local_unnamed_addr #5

; Function Attrs: cold nofree noreturn nounwind
declare void @abort() local_unnamed_addr #6

; Function Attrs: nounwind ssp uwtable(sync)
define internal void @mml_sys_flush() local_unnamed_addr #7 {
  %1 = load ptr, ptr @stdout_buffer, align 8, !tbaa !12
  %2 = icmp eq ptr %1, null
  br i1 %2, label %3, label %14

3:                                                ; preds = %0
  %4 = tail call dereferenceable_or_null(32) ptr @malloc(i64 noundef 32) #12
  %5 = icmp eq ptr %4, null
  br i1 %5, label %6, label %7

6:                                                ; preds = %3
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.23)
  unreachable

7:                                                ; preds = %3
  store <2 x i64> <i64 8192, i64 0>, ptr %4, align 8, !tbaa !14
  %8 = getelementptr inbounds nuw i8, ptr %4, i64 24
  store i32 1, ptr %8, align 8, !tbaa !16
  %9 = tail call dereferenceable_or_null(8192) ptr @malloc(i64 noundef 8192) #12
  %10 = getelementptr inbounds nuw i8, ptr %4, i64 16
  store ptr %9, ptr %10, align 8, !tbaa !19
  %11 = icmp eq ptr %9, null
  br i1 %11, label %12, label %13

12:                                               ; preds = %7
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.23)
  unreachable

13:                                               ; preds = %7
  store ptr %4, ptr @stdout_buffer, align 8, !tbaa !12
  br label %18

14:                                               ; preds = %0
  %15 = getelementptr inbounds nuw i8, ptr %1, i64 16
  %16 = load ptr, ptr %15, align 8, !tbaa !19
  %17 = icmp eq ptr %16, null
  br i1 %17, label %28, label %18

18:                                               ; preds = %13, %14
  %19 = phi ptr [ %4, %13 ], [ %1, %14 ]
  %20 = phi ptr [ %9, %13 ], [ %16, %14 ]
  %21 = getelementptr inbounds nuw i8, ptr %19, i64 8
  %22 = load i64, ptr %21, align 8, !tbaa !20
  %23 = icmp eq i64 %22, 0
  br i1 %23, label %28, label %24

24:                                               ; preds = %18
  %25 = getelementptr inbounds nuw i8, ptr %19, i64 24
  %26 = load i32, ptr %25, align 8, !tbaa !16
  %27 = tail call i64 @"\01_write"(i32 noundef %26, ptr noundef nonnull %20, i64 noundef %22) #13
  store i64 0, ptr %21, align 8, !tbaa !20
  br label %28

28:                                               ; preds = %24, %18, %14
  ret void
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.umin.i64(i64, i64) #8

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #9

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #9

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #9

; Function Attrs: mustprogress nounwind willreturn allockind("free") memory(argmem: readwrite, inaccessiblemem: readwrite)
declare void @free(ptr allocptr noundef captures(none)) local_unnamed_addr #10

; Function Attrs: nounwind ssp uwtable(sync)
define internal void @println([2 x i64] %0) local_unnamed_addr #7 {
  %2 = extractvalue [2 x i64] %0, 0
  %3 = extractvalue [2 x i64] %0, 1
  %4 = inttoptr i64 %3 to ptr
  %5 = load ptr, ptr @stdout_buffer, align 8, !tbaa !12
  %6 = icmp eq ptr %5, null
  br i1 %6, label %7, label %18

7:                                                ; preds = %1
  %8 = tail call dereferenceable_or_null(32) ptr @malloc(i64 noundef 32) #12
  %9 = icmp eq ptr %8, null
  br i1 %9, label %10, label %11

10:                                               ; preds = %7
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.23)
  unreachable

11:                                               ; preds = %7
  store <2 x i64> <i64 8192, i64 0>, ptr %8, align 8, !tbaa !14
  %12 = getelementptr inbounds nuw i8, ptr %8, i64 24
  store i32 1, ptr %12, align 8, !tbaa !16
  %13 = tail call dereferenceable_or_null(8192) ptr @malloc(i64 noundef 8192) #12
  %14 = getelementptr inbounds nuw i8, ptr %8, i64 16
  store ptr %13, ptr %14, align 8, !tbaa !19
  %15 = icmp eq ptr %13, null
  br i1 %15, label %16, label %17

16:                                               ; preds = %11
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.23)
  unreachable

17:                                               ; preds = %11
  store ptr %8, ptr @stdout_buffer, align 8, !tbaa !12
  br label %18

18:                                               ; preds = %17, %1
  %19 = phi ptr [ %8, %17 ], [ %5, %1 ]
  %20 = shl i64 %2, 32
  %21 = icmp ne i64 %3, 0
  %22 = icmp ne i64 %20, 0
  %23 = and i1 %21, %22
  br i1 %23, label %27, label %24

24:                                               ; preds = %18
  %25 = getelementptr inbounds nuw i8, ptr %19, i64 8
  %26 = load i64, ptr %25, align 8, !tbaa !20
  br label %.loopexit10

27:                                               ; preds = %18
  %28 = ashr exact i64 %20, 32
  %29 = getelementptr inbounds nuw i8, ptr %19, i64 8
  %30 = getelementptr inbounds nuw i8, ptr %19, i64 16
  %31 = getelementptr inbounds nuw i8, ptr %19, i64 24
  %32 = load i64, ptr %29, align 8, !tbaa !20
  br label %33

33:                                               ; preds = %27, %49
  %34 = phi i64 [ %57, %49 ], [ %32, %27 ]
  %35 = phi i64 [ %59, %49 ], [ %28, %27 ]
  %36 = phi ptr [ %58, %49 ], [ %4, %27 ]
  %37 = load i64, ptr %19, align 8, !tbaa !21
  %38 = icmp eq i64 %34, %37
  %39 = load ptr, ptr %30, align 8, !tbaa !19
  br i1 %38, label %40, label %49

40:                                               ; preds = %33
  %41 = icmp eq ptr %39, null
  %42 = icmp eq i64 %34, 0
  %43 = or i1 %42, %41
  br i1 %43, label %49, label %44

44:                                               ; preds = %40
  %45 = load i32, ptr %31, align 8, !tbaa !16
  %46 = tail call i64 @"\01_write"(i32 noundef %45, ptr noundef nonnull %39, i64 noundef %34) #13
  store i64 0, ptr %29, align 8, !tbaa !20
  %47 = load i64, ptr %19, align 8, !tbaa !21
  %48 = load ptr, ptr %30, align 8, !tbaa !19
  br label %49

49:                                               ; preds = %44, %40, %33
  %50 = phi ptr [ %48, %44 ], [ %39, %40 ], [ %39, %33 ]
  %51 = phi i64 [ 0, %44 ], [ %34, %40 ], [ %34, %33 ]
  %52 = phi i64 [ %47, %44 ], [ %34, %40 ], [ %37, %33 ]
  %53 = sub i64 %52, %51
  %54 = tail call i64 @llvm.umin.i64(i64 %35, i64 %53)
  %55 = getelementptr inbounds nuw i8, ptr %50, i64 %51
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef align 1 %55, ptr noundef align 1 %36, i64 noundef %54, i1 noundef false) #13
  %56 = load i64, ptr %29, align 8, !tbaa !20
  %57 = add i64 %56, %54
  store i64 %57, ptr %29, align 8, !tbaa !20
  %58 = getelementptr inbounds nuw i8, ptr %36, i64 %54
  %59 = sub i64 %35, %54
  %60 = icmp eq i64 %59, 0
  br i1 %60, label %.loopexit10, label %33

.loopexit10:                                      ; preds = %49, %24
  %61 = phi i64 [ %26, %24 ], [ %57, %49 ]
  %62 = getelementptr inbounds nuw i8, ptr %19, i64 8
  %63 = getelementptr inbounds nuw i8, ptr %19, i64 16
  %64 = getelementptr inbounds nuw i8, ptr %19, i64 24
  br label %65

65:                                               ; preds = %.loopexit10, %86
  %66 = phi i64 [ %61, %.loopexit10 ], [ %92, %86 ]
  %67 = phi ptr [ @.str.1, %.loopexit10 ], [ %93, %86 ]
  %68 = load i64, ptr %19, align 8, !tbaa !21
  %69 = icmp eq i64 %66, %68
  %70 = load ptr, ptr %63, align 8, !tbaa !19
  br i1 %69, label %75, label %.thread

.thread:                                          ; preds = %65
  %71 = getelementptr inbounds nuw i8, ptr %70, i64 %66
  %72 = load i8, ptr %67, align 1
  store i8 %72, ptr %71, align 1
  %73 = load i64, ptr %62, align 8, !tbaa !20
  %74 = add i64 %73, 1
  store i64 %74, ptr %62, align 8, !tbaa !20
  br label %.loopexit

75:                                               ; preds = %65
  %76 = icmp eq ptr %70, null
  %77 = icmp eq i64 %66, 0
  %78 = or i1 %77, %76
  br i1 %78, label %86, label %79

79:                                               ; preds = %75
  %80 = load i32, ptr %64, align 8, !tbaa !16
  %81 = tail call i64 @"\01_write"(i32 noundef %80, ptr noundef nonnull %70, i64 noundef %66) #13
  store i64 0, ptr %62, align 8, !tbaa !20
  %82 = load i64, ptr %19, align 8, !tbaa !21
  %83 = load ptr, ptr %63, align 8, !tbaa !19
  %84 = icmp ne i64 %82, 0
  %85 = zext i1 %84 to i64
  br label %86

86:                                               ; preds = %79, %75
  %87 = phi ptr [ %83, %79 ], [ %70, %75 ]
  %88 = phi i64 [ 0, %79 ], [ %66, %75 ]
  %89 = phi i64 [ %85, %79 ], [ 0, %75 ]
  %90 = getelementptr inbounds nuw i8, ptr %87, i64 %88
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef align 1 %90, ptr noundef align 1 %67, i64 noundef %89, i1 noundef false) #13
  %91 = load i64, ptr %62, align 8, !tbaa !20
  %92 = add i64 %91, %89
  store i64 %92, ptr %62, align 8, !tbaa !20
  %93 = getelementptr inbounds nuw i8, ptr %67, i64 %89
  %94 = icmp eq i64 %89, 0
  br i1 %94, label %65, label %.loopexit

.loopexit:                                        ; preds = %86, %.thread
  ret void
}

; Function Attrs: nounwind ssp uwtable(sync)
define internal [2 x i64] @concat([2 x i64] %0, [2 x i64] %1) local_unnamed_addr #7 {
  %3 = extractvalue [2 x i64] %0, 0
  %4 = trunc i64 %3 to i32
  %5 = extractvalue [2 x i64] %0, 1
  %6 = inttoptr i64 %5 to ptr
  %7 = extractvalue [2 x i64] %1, 0
  %8 = trunc i64 %7 to i32
  %9 = extractvalue [2 x i64] %1, 1
  %10 = inttoptr i64 %9 to ptr
  %11 = icmp ne i64 %5, 0
  %12 = icmp ne i64 %9, 0
  %13 = select i1 %11, i1 true, i1 %12
  br i1 %13, label %14, label %62

14:                                               ; preds = %2
  br i1 %11, label %30, label %15

15:                                               ; preds = %14
  %16 = icmp sgt i32 %8, -1
  br i1 %16, label %18, label %17

17:                                               ; preds = %15
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.3)
  unreachable

18:                                               ; preds = %15
  %19 = icmp ne i32 %8, 0
  %20 = select i1 %19, i1 %12, i1 false
  br i1 %20, label %21, label %62

21:                                               ; preds = %18
  %22 = and i64 %7, 2147483647
  %23 = add nuw nsw i64 %22, 1
  %24 = tail call ptr @malloc(i64 noundef %23) #12
  %25 = icmp eq ptr %24, null
  br i1 %25, label %26, label %27

26:                                               ; preds = %21
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.23)
  unreachable

27:                                               ; preds = %21
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %24, ptr noundef nonnull align 1 %10, i64 noundef %22, i1 noundef false) #13
  %28 = getelementptr inbounds nuw i8, ptr %24, i64 %22
  store i8 0, ptr %28, align 1, !tbaa !10
  %29 = ptrtoint ptr %24 to i64
  br label %62

30:                                               ; preds = %14
  br i1 %12, label %45, label %31

31:                                               ; preds = %30
  %32 = icmp sgt i32 %4, -1
  br i1 %32, label %34, label %33

33:                                               ; preds = %31
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.3)
  unreachable

34:                                               ; preds = %31
  %35 = icmp eq i32 %4, 0
  br i1 %35, label %62, label %36

36:                                               ; preds = %34
  %37 = and i64 %3, 2147483647
  %38 = add nuw nsw i64 %37, 1
  %39 = tail call ptr @malloc(i64 noundef %38) #12
  %40 = icmp eq ptr %39, null
  br i1 %40, label %41, label %42

41:                                               ; preds = %36
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.23)
  unreachable

42:                                               ; preds = %36
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %39, ptr noundef nonnull align 1 %6, i64 noundef %37, i1 noundef false) #13
  %43 = getelementptr inbounds nuw i8, ptr %39, i64 %37
  store i8 0, ptr %43, align 1, !tbaa !10
  %44 = ptrtoint ptr %39 to i64
  br label %62

45:                                               ; preds = %30
  %46 = shl i64 %3, 32
  %47 = ashr exact i64 %46, 32
  %48 = shl i64 %7, 32
  %49 = ashr exact i64 %48, 32
  %50 = add nsw i64 %49, %47
  %51 = icmp ugt i64 %50, 2147483647
  br i1 %51, label %52, label %53

52:                                               ; preds = %45
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.24)
  unreachable

53:                                               ; preds = %45
  %54 = add nuw nsw i64 %50, 1
  %55 = tail call ptr @malloc(i64 noundef %54) #12
  %56 = icmp eq ptr %55, null
  br i1 %56, label %57, label %58

57:                                               ; preds = %53
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.23)
  unreachable

58:                                               ; preds = %53
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %55, ptr noundef nonnull align 1 %6, i64 noundef %47, i1 noundef false) #13
  %59 = getelementptr inbounds i8, ptr %55, i64 %47
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %59, ptr noundef nonnull align 1 %10, i64 noundef %49, i1 noundef false) #13
  %60 = getelementptr inbounds nuw i8, ptr %55, i64 %50
  store i8 0, ptr %60, align 1, !tbaa !10
  %61 = ptrtoint ptr %55 to i64
  br label %62

62:                                               ; preds = %42, %34, %27, %18, %2, %58
  %63 = phi i64 [ %50, %58 ], [ 0, %18 ], [ 0, %2 ], [ %7, %27 ], [ %3, %42 ], [ 0, %34 ]
  %64 = phi i64 [ %61, %58 ], [ 0, %18 ], [ 0, %2 ], [ %29, %27 ], [ %44, %42 ], [ 0, %34 ]
  %65 = and i64 %63, 2147483647
  %66 = insertvalue [2 x i64] poison, i64 %65, 0
  %67 = insertvalue [2 x i64] %66, i64 %64, 1
  ret [2 x i64] %67
}

; Function Attrs: nounwind ssp uwtable(sync)
define internal [2 x i64] @int_to_str(i32 noundef %0) local_unnamed_addr #7 {
  %2 = alloca [10 x i8], align 1
  %3 = alloca [12 x i8], align 1
  call void @llvm.lifetime.start.p0(ptr nonnull %3) #13
  call void @llvm.lifetime.start.p0(ptr nonnull %2) #13
  %4 = icmp slt i32 %0, 0
  br i1 %4, label %5, label %8

5:                                                ; preds = %1
  %6 = getelementptr inbounds nuw i8, ptr %3, i64 1
  store i8 45, ptr %3, align 1, !tbaa !10
  %7 = sub i32 0, %0
  br label %8

8:                                                ; preds = %5, %1
  %9 = phi ptr [ %6, %5 ], [ %3, %1 ]
  %10 = phi i64 [ 1, %5 ], [ 0, %1 ]
  %11 = phi i32 [ %7, %5 ], [ %0, %1 ]
  br label %12

12:                                               ; preds = %12, %8
  %13 = phi i32 [ %11, %8 ], [ %15, %12 ]
  %14 = phi i64 [ 0, %8 ], [ %20, %12 ]
  %15 = udiv i32 %13, 10
  %16 = mul i32 %15, 246
  %17 = add i32 %16, %13
  %18 = trunc i32 %17 to i8
  %19 = add i8 %18, 48
  %20 = add i64 %14, 1
  %21 = getelementptr inbounds nuw i8, ptr %2, i64 %14
  store i8 %19, ptr %21, align 1, !tbaa !10
  %22 = icmp ult i32 %13, 10
  br i1 %22, label %23, label %12, !llvm.loop !22

23:                                               ; preds = %12
  %24 = add i64 %20, %10
  %25 = icmp ugt i64 %24, 11
  br i1 %25, label %.loopexit, label %26

26:                                               ; preds = %23
  %27 = icmp eq i64 %20, 0
  br i1 %27, label %.loopexit, label %28

28:                                               ; preds = %26
  %29 = icmp ult i64 %20, 8
  br i1 %29, label %.preheader, label %30

30:                                               ; preds = %28
  %31 = icmp ult i64 %20, 64
  br i1 %31, label %63, label %32

32:                                               ; preds = %30
  %33 = and i64 %20, -64
  br label %34

34:                                               ; preds = %34, %32
  %35 = phi i64 [ 0, %32 ], [ %54, %34 ]
  %36 = sub i64 %14, %35
  %37 = getelementptr inbounds nuw i8, ptr %2, i64 %36
  %38 = getelementptr inbounds i8, ptr %37, i64 -15
  %39 = getelementptr inbounds i8, ptr %37, i64 -31
  %40 = getelementptr inbounds i8, ptr %37, i64 -47
  %41 = getelementptr inbounds i8, ptr %37, i64 -63
  %42 = load <16 x i8>, ptr %38, align 1, !tbaa !10
  %43 = load <16 x i8>, ptr %39, align 1, !tbaa !10
  %44 = load <16 x i8>, ptr %40, align 1, !tbaa !10
  %45 = load <16 x i8>, ptr %41, align 1, !tbaa !10
  %46 = shufflevector <16 x i8> %42, <16 x i8> poison, <16 x i32> <i32 15, i32 14, i32 13, i32 12, i32 11, i32 10, i32 9, i32 8, i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %47 = shufflevector <16 x i8> %43, <16 x i8> poison, <16 x i32> <i32 15, i32 14, i32 13, i32 12, i32 11, i32 10, i32 9, i32 8, i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %48 = shufflevector <16 x i8> %44, <16 x i8> poison, <16 x i32> <i32 15, i32 14, i32 13, i32 12, i32 11, i32 10, i32 9, i32 8, i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %49 = shufflevector <16 x i8> %45, <16 x i8> poison, <16 x i32> <i32 15, i32 14, i32 13, i32 12, i32 11, i32 10, i32 9, i32 8, i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %50 = getelementptr inbounds nuw i8, ptr %9, i64 %35
  %51 = getelementptr inbounds nuw i8, ptr %50, i64 16
  %52 = getelementptr inbounds nuw i8, ptr %50, i64 32
  %53 = getelementptr inbounds nuw i8, ptr %50, i64 48
  store <16 x i8> %46, ptr %50, align 1, !tbaa !10
  store <16 x i8> %47, ptr %51, align 1, !tbaa !10
  store <16 x i8> %48, ptr %52, align 1, !tbaa !10
  store <16 x i8> %49, ptr %53, align 1, !tbaa !10
  %54 = add nuw i64 %35, 64
  %55 = icmp eq i64 %54, %33
  br i1 %55, label %56, label %34, !llvm.loop !24

56:                                               ; preds = %34
  %57 = or disjoint i64 %33, %10
  %58 = icmp eq i64 %20, %33
  br i1 %58, label %.loopexit, label %59

59:                                               ; preds = %56
  %60 = and i64 %20, 63
  %61 = and i64 %20, 56
  %62 = icmp eq i64 %61, 0
  br i1 %62, label %.preheader, label %63, !prof !27

63:                                               ; preds = %30, %59
  %64 = phi i64 [ %33, %59 ], [ 0, %30 ]
  %65 = and i64 %20, -8
  br label %66

66:                                               ; preds = %66, %63
  %67 = phi i64 [ %64, %63 ], [ %74, %66 ]
  %68 = sub i64 %14, %67
  %69 = getelementptr inbounds nuw i8, ptr %2, i64 %68
  %70 = getelementptr inbounds i8, ptr %69, i64 -7
  %71 = load <8 x i8>, ptr %70, align 1, !tbaa !10
  %72 = shufflevector <8 x i8> %71, <8 x i8> poison, <8 x i32> <i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %73 = getelementptr inbounds nuw i8, ptr %9, i64 %67
  store <8 x i8> %72, ptr %73, align 1, !tbaa !10
  %74 = add nuw i64 %67, 8
  %75 = icmp eq i64 %74, %65
  br i1 %75, label %76, label %66, !llvm.loop !28

76:                                               ; preds = %66
  %77 = and i64 %20, 7
  %78 = or disjoint i64 %65, %10
  %79 = icmp eq i64 %20, %65
  br i1 %79, label %.loopexit, label %.preheader

.preheader:                                       ; preds = %28, %59, %76
  %.ph = phi i64 [ %77, %76 ], [ %60, %59 ], [ %20, %28 ]
  %.ph17 = phi i64 [ %78, %76 ], [ %57, %59 ], [ %10, %28 ]
  br label %80

80:                                               ; preds = %.preheader, %80
  %81 = phi i64 [ %83, %80 ], [ %.ph, %.preheader ]
  %82 = phi i64 [ %86, %80 ], [ %.ph17, %.preheader ]
  %83 = add i64 %81, -1
  %84 = getelementptr inbounds nuw i8, ptr %2, i64 %83
  %85 = load i8, ptr %84, align 1, !tbaa !10
  %86 = add i64 %82, 1
  %87 = getelementptr inbounds nuw i8, ptr %3, i64 %82
  store i8 %85, ptr %87, align 1, !tbaa !10
  %88 = icmp eq i64 %83, 0
  br i1 %88, label %.loopexit, label %80, !llvm.loop !29

.loopexit:                                        ; preds = %80, %56, %76, %26, %23
  %89 = phi i64 [ 0, %23 ], [ %10, %26 ], [ %78, %76 ], [ %57, %56 ], [ %86, %80 ]
  call void @llvm.lifetime.end.p0(ptr nonnull %2) #13
  %90 = add i64 %89, 1
  %91 = tail call ptr @malloc(i64 noundef %90) #12
  %92 = icmp eq ptr %91, null
  br i1 %92, label %93, label %94

93:                                               ; preds = %.loopexit
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.23)
  unreachable

94:                                               ; preds = %.loopexit
  call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %91, ptr noundef nonnull align 1 %3, i64 noundef %89, i1 noundef false) #13
  %95 = getelementptr inbounds nuw i8, ptr %91, i64 %89
  store i8 0, ptr %95, align 1, !tbaa !10
  call void @llvm.lifetime.end.p0(ptr nonnull %3) #13
  %96 = and i64 %89, 4294967295
  %97 = insertvalue [2 x i64] poison, i64 %96, 0
  %98 = ptrtoint ptr %91 to i64
  %99 = insertvalue [2 x i64] %97, i64 %98, 1
  ret [2 x i64] %99
}

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.abs.i32(i32, i1 immarg) #11

attributes #0 = { nounwind "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #1 = { nofree nosync nounwind memory(readwrite, inaccessiblemem: none, target_mem: none) "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #2 = { mustprogress nofree nounwind willreturn allockind("alloc,uninitialized") allocsize(0) memory(inaccessiblemem: readwrite, errnomem: write) "alloc-family"="malloc" "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #3 = { cold noreturn nounwind ssp uwtable(sync) "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #4 = { "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #5 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: read) "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #6 = { cold nofree noreturn nounwind "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #7 = { nounwind ssp uwtable(sync) "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #8 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #9 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #10 = { mustprogress nounwind willreturn allockind("free") memory(argmem: readwrite, inaccessiblemem: readwrite) "alloc-family"="malloc" "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #11 = { nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #12 = { allocsize(0) }
attributes #13 = { nounwind }
attributes #14 = { cold noreturn nounwind }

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
!11 = !{!3, !3, i64 0}
!12 = !{!13, !13, i64 0}
!13 = !{!"any pointer", !4, i64 0}
!14 = !{!15, !15, i64 0}
!15 = !{!"long", !4, i64 0}
!16 = !{!17, !3, i64 24}
!17 = !{!"", !15, i64 0, !15, i64 8, !18, i64 16, !3, i64 24}
!18 = !{!"p1 omnipotent char", !13, i64 0}
!19 = !{!17, !18, i64 16}
!20 = !{!17, !15, i64 8}
!21 = !{!17, !15, i64 0}
!22 = distinct !{!22, !23}
!23 = !{!"llvm.loop.mustprogress"}
!24 = distinct !{!24, !23, !25, !26}
!25 = !{!"llvm.loop.isvectorized", i32 1}
!26 = !{!"llvm.loop.unroll.runtime.disable"}
!27 = !{!"branch_weights", i32 8, i32 56}
!28 = distinct !{!28, !23, !25, !26}
!29 = distinct !{!29, !23, !26, !25}
