; ModuleID = 'Nqueens_opt.bc'
source_filename = "llvm-link"
target datalayout = "e-m:o-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-n32:64-S128-Fn32"
target triple = "arm64-apple-macosx26.0.0"

%struct.Array = type { i32, ptr }

@str.0 = private unnamed_addr constant [14 x i8] c"Solutions for ", align 1
@str.1 = private unnamed_addr constant [9 x i8] c"-queens: ", align 1
@.str.1 = private unnamed_addr constant [2 x i8] c"\0A\00", align 1
@.str.30 = private unnamed_addr constant [8 x i8] c"panic: \00", align 1
@.str.31 = private unnamed_addr constant [14 x i8] c"out of memory\00", align 1
@stdout_buffer = internal unnamed_addr global ptr null, align 8
@.str.32 = private unnamed_addr constant [27 x i8] c"length exceeds Int32 range\00", align 1

; Function Attrs: nofree nosync nounwind memory(readwrite, inaccessiblemem: none, target_mem: none)
define internal fastcc i32 @nqueens_solve_cols(%struct.Array %0, i32 %1) unnamed_addr #0 {
entry:
  br label %tailrecurse

tailrecurse:                                      ; preds = %tailrec.else.11.us.preheader, %entry
  %accumulator.tr = phi i32 [ 0, %entry ], [ %25, %tailrec.else.11.us.preheader ]
  %.tr1 = phi i32 [ %1, %entry ], [ %2, %tailrec.else.11.us.preheader ]
  %.fr10 = freeze i32 %.tr1
  %.not2.i.i = icmp slt i32 %.fr10, 1
  %source.i.i.i = extractvalue %struct.Array %0, 1
  %wide.trip.count.i.i = zext nneg i32 %.fr10 to i64
  %slot.i = getelementptr inbounds nuw [4 x i8], ptr %source.i.i.i, i64 %wide.trip.count.i.i
  %2 = add i32 %.fr10, 1
  br i1 %.not2.i.i, label %tailrec.else.11.us.preheader, label %entry.split

tailrec.else.11.us.preheader:                     ; preds = %tailrecurse
  %3 = sext i32 %.fr10 to i64
  %slot.i5 = getelementptr inbounds [4 x i8], ptr %source.i.i.i, i64 %3
  store i32 0, ptr %slot.i5, align 4
  %4 = tail call fastcc i32 @nqueens_solve_cols(%struct.Array %0, i32 %2)
  store i32 1, ptr %slot.i5, align 4
  %5 = tail call fastcc i32 @nqueens_solve_cols(%struct.Array %0, i32 %2)
  %6 = add i32 %5, %4
  store i32 2, ptr %slot.i5, align 4
  %7 = tail call fastcc i32 @nqueens_solve_cols(%struct.Array %0, i32 %2)
  %8 = add i32 %7, %6
  store i32 3, ptr %slot.i5, align 4
  %9 = tail call fastcc i32 @nqueens_solve_cols(%struct.Array %0, i32 %2)
  %10 = add i32 %9, %8
  store i32 4, ptr %slot.i5, align 4
  %11 = tail call fastcc i32 @nqueens_solve_cols(%struct.Array %0, i32 %2)
  %12 = add i32 %11, %10
  store i32 5, ptr %slot.i5, align 4
  %13 = tail call fastcc i32 @nqueens_solve_cols(%struct.Array %0, i32 %2)
  %14 = add i32 %13, %12
  store i32 6, ptr %slot.i5, align 4
  %15 = tail call fastcc i32 @nqueens_solve_cols(%struct.Array %0, i32 %2)
  %16 = add i32 %15, %14
  store i32 7, ptr %slot.i5, align 4
  %17 = tail call fastcc i32 @nqueens_solve_cols(%struct.Array %0, i32 %2)
  %18 = add i32 %17, %16
  store i32 8, ptr %slot.i5, align 4
  %19 = tail call fastcc i32 @nqueens_solve_cols(%struct.Array %0, i32 %2)
  %20 = add i32 %19, %18
  store i32 9, ptr %slot.i5, align 4
  %21 = tail call fastcc i32 @nqueens_solve_cols(%struct.Array %0, i32 %2)
  %22 = add i32 %21, %20
  store i32 10, ptr %slot.i5, align 4
  %23 = tail call fastcc i32 @nqueens_solve_cols(%struct.Array %0, i32 %2)
  %24 = add i32 %23, %22
  store i32 11, ptr %slot.i5, align 4
  %25 = add i32 %accumulator.tr, %24
  br label %tailrecurse

entry.split:                                      ; preds = %tailrecurse
  %26 = icmp eq i32 %.fr10, 11
  br i1 %26, label %tailrec.else.9.i.i.us, label %tailrec.else.9.i.i

tailrec.else.9.i.i.us:                            ; preds = %entry.split, %loop.header.i.i.us
  %indvars.iv.i.i.us = phi i64 [ %indvars.iv.next.i.i.us, %loop.header.i.i.us ], [ 0, %entry.split ]
  %slot.i.i.i.us = getelementptr inbounds nuw [4 x i8], ptr %source.i.i.i, i64 %indvars.iv.i.i.us
  %old.i.i.i.us = load i32, ptr %slot.i.i.i.us, align 4
  %27 = icmp ne i32 %old.i.i.i.us, 0
  %28 = trunc nuw nsw i64 %indvars.iv.i.i.us to i32
  %29 = sub i32 11, %28
  %30 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %29, i1 false)
  %31 = tail call i32 @llvm.abs.i32(i32 %old.i.i.i.us, i1 false)
  %32 = icmp ne i32 %30, %31
  %brmerge.not.i.i.us = select i1 %27, i1 %32, i1 false
  br i1 %brmerge.not.i.i.us, label %loop.header.i.i.us, label %merge15.us7

loop.header.i.i.us:                               ; preds = %tailrec.else.9.i.i.us
  %indvars.iv.next.i.i.us = add nuw nsw i64 %indvars.iv.i.i.us, 1
  %exitcond.not.i.i.us = icmp eq i64 %indvars.iv.next.i.i.us, %wide.trip.count.i.i
  br i1 %exitcond.not.i.i.us, label %then13.us, label %tailrec.else.9.i.i.us

then13.us:                                        ; preds = %loop.header.i.i.us
  store i32 0, ptr %slot.i, align 4
  br label %merge15.us7

merge15.us7:                                      ; preds = %tailrec.else.9.i.i.us, %then13.us
  %33 = phi i32 [ 1, %then13.us ], [ 0, %tailrec.else.9.i.i.us ]
  br label %tailrec.else.9.i.i.us.1

tailrec.else.9.i.i.us.1:                          ; preds = %loop.header.i.i.us.1, %merge15.us7
  %indvars.iv.i.i.us.1 = phi i64 [ 0, %merge15.us7 ], [ %indvars.iv.next.i.i.us.1, %loop.header.i.i.us.1 ]
  %slot.i.i.i.us.1 = getelementptr inbounds nuw [4 x i8], ptr %source.i.i.i, i64 %indvars.iv.i.i.us.1
  %old.i.i.i.us.1 = load i32, ptr %slot.i.i.i.us.1, align 4
  %34 = icmp ne i32 %old.i.i.i.us.1, 1
  %35 = trunc nuw nsw i64 %indvars.iv.i.i.us.1 to i32
  %36 = sub i32 11, %35
  %37 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %36, i1 false)
  %38 = sub i32 1, %old.i.i.i.us.1
  %39 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %38, i1 false)
  %40 = icmp ne i32 %37, %39
  %brmerge.not.i.i.us.1 = select i1 %34, i1 %40, i1 false
  br i1 %brmerge.not.i.i.us.1, label %loop.header.i.i.us.1, label %merge15.us7.1

loop.header.i.i.us.1:                             ; preds = %tailrec.else.9.i.i.us.1
  %indvars.iv.next.i.i.us.1 = add nuw nsw i64 %indvars.iv.i.i.us.1, 1
  %exitcond.not.i.i.us.1 = icmp eq i64 %indvars.iv.next.i.i.us.1, %wide.trip.count.i.i
  br i1 %exitcond.not.i.i.us.1, label %then13.us.1, label %tailrec.else.9.i.i.us.1

then13.us.1:                                      ; preds = %loop.header.i.i.us.1
  store i32 1, ptr %slot.i, align 4
  br label %merge15.us7.1

merge15.us7.1:                                    ; preds = %tailrec.else.9.i.i.us.1, %then13.us.1
  %41 = phi i32 [ 1, %then13.us.1 ], [ 0, %tailrec.else.9.i.i.us.1 ]
  %42 = add nuw nsw i32 %41, %33
  br label %tailrec.else.9.i.i.us.2

tailrec.else.9.i.i.us.2:                          ; preds = %loop.header.i.i.us.2, %merge15.us7.1
  %indvars.iv.i.i.us.2 = phi i64 [ 0, %merge15.us7.1 ], [ %indvars.iv.next.i.i.us.2, %loop.header.i.i.us.2 ]
  %slot.i.i.i.us.2 = getelementptr inbounds nuw [4 x i8], ptr %source.i.i.i, i64 %indvars.iv.i.i.us.2
  %old.i.i.i.us.2 = load i32, ptr %slot.i.i.i.us.2, align 4
  %43 = icmp ne i32 %old.i.i.i.us.2, 2
  %44 = trunc nuw nsw i64 %indvars.iv.i.i.us.2 to i32
  %45 = sub i32 11, %44
  %46 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %45, i1 false)
  %47 = sub i32 2, %old.i.i.i.us.2
  %48 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %47, i1 false)
  %49 = icmp ne i32 %46, %48
  %brmerge.not.i.i.us.2 = select i1 %43, i1 %49, i1 false
  br i1 %brmerge.not.i.i.us.2, label %loop.header.i.i.us.2, label %merge15.us7.2

loop.header.i.i.us.2:                             ; preds = %tailrec.else.9.i.i.us.2
  %indvars.iv.next.i.i.us.2 = add nuw nsw i64 %indvars.iv.i.i.us.2, 1
  %exitcond.not.i.i.us.2 = icmp eq i64 %indvars.iv.next.i.i.us.2, %wide.trip.count.i.i
  br i1 %exitcond.not.i.i.us.2, label %then13.us.2, label %tailrec.else.9.i.i.us.2

then13.us.2:                                      ; preds = %loop.header.i.i.us.2
  store i32 2, ptr %slot.i, align 4
  br label %merge15.us7.2

merge15.us7.2:                                    ; preds = %tailrec.else.9.i.i.us.2, %then13.us.2
  %50 = phi i32 [ 1, %then13.us.2 ], [ 0, %tailrec.else.9.i.i.us.2 ]
  %51 = add nuw nsw i32 %50, %42
  br label %tailrec.else.9.i.i.us.3

tailrec.else.9.i.i.us.3:                          ; preds = %loop.header.i.i.us.3, %merge15.us7.2
  %indvars.iv.i.i.us.3 = phi i64 [ 0, %merge15.us7.2 ], [ %indvars.iv.next.i.i.us.3, %loop.header.i.i.us.3 ]
  %slot.i.i.i.us.3 = getelementptr inbounds nuw [4 x i8], ptr %source.i.i.i, i64 %indvars.iv.i.i.us.3
  %old.i.i.i.us.3 = load i32, ptr %slot.i.i.i.us.3, align 4
  %52 = icmp ne i32 %old.i.i.i.us.3, 3
  %53 = trunc nuw nsw i64 %indvars.iv.i.i.us.3 to i32
  %54 = sub i32 11, %53
  %55 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %54, i1 false)
  %56 = sub i32 3, %old.i.i.i.us.3
  %57 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %56, i1 false)
  %58 = icmp ne i32 %55, %57
  %brmerge.not.i.i.us.3 = select i1 %52, i1 %58, i1 false
  br i1 %brmerge.not.i.i.us.3, label %loop.header.i.i.us.3, label %merge15.us7.3

loop.header.i.i.us.3:                             ; preds = %tailrec.else.9.i.i.us.3
  %indvars.iv.next.i.i.us.3 = add nuw nsw i64 %indvars.iv.i.i.us.3, 1
  %exitcond.not.i.i.us.3 = icmp eq i64 %indvars.iv.next.i.i.us.3, %wide.trip.count.i.i
  br i1 %exitcond.not.i.i.us.3, label %then13.us.3, label %tailrec.else.9.i.i.us.3

then13.us.3:                                      ; preds = %loop.header.i.i.us.3
  store i32 3, ptr %slot.i, align 4
  br label %merge15.us7.3

merge15.us7.3:                                    ; preds = %tailrec.else.9.i.i.us.3, %then13.us.3
  %59 = phi i32 [ 1, %then13.us.3 ], [ 0, %tailrec.else.9.i.i.us.3 ]
  %60 = add nuw nsw i32 %59, %51
  br label %tailrec.else.9.i.i.us.4

tailrec.else.9.i.i.us.4:                          ; preds = %loop.header.i.i.us.4, %merge15.us7.3
  %indvars.iv.i.i.us.4 = phi i64 [ 0, %merge15.us7.3 ], [ %indvars.iv.next.i.i.us.4, %loop.header.i.i.us.4 ]
  %slot.i.i.i.us.4 = getelementptr inbounds nuw [4 x i8], ptr %source.i.i.i, i64 %indvars.iv.i.i.us.4
  %old.i.i.i.us.4 = load i32, ptr %slot.i.i.i.us.4, align 4
  %61 = icmp ne i32 %old.i.i.i.us.4, 4
  %62 = trunc nuw nsw i64 %indvars.iv.i.i.us.4 to i32
  %63 = sub i32 11, %62
  %64 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %63, i1 false)
  %65 = sub i32 4, %old.i.i.i.us.4
  %66 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %65, i1 false)
  %67 = icmp ne i32 %64, %66
  %brmerge.not.i.i.us.4 = select i1 %61, i1 %67, i1 false
  br i1 %brmerge.not.i.i.us.4, label %loop.header.i.i.us.4, label %merge15.us7.4

loop.header.i.i.us.4:                             ; preds = %tailrec.else.9.i.i.us.4
  %indvars.iv.next.i.i.us.4 = add nuw nsw i64 %indvars.iv.i.i.us.4, 1
  %exitcond.not.i.i.us.4 = icmp eq i64 %indvars.iv.next.i.i.us.4, %wide.trip.count.i.i
  br i1 %exitcond.not.i.i.us.4, label %then13.us.4, label %tailrec.else.9.i.i.us.4

then13.us.4:                                      ; preds = %loop.header.i.i.us.4
  store i32 4, ptr %slot.i, align 4
  br label %merge15.us7.4

merge15.us7.4:                                    ; preds = %tailrec.else.9.i.i.us.4, %then13.us.4
  %68 = phi i32 [ 1, %then13.us.4 ], [ 0, %tailrec.else.9.i.i.us.4 ]
  %69 = add nuw nsw i32 %68, %60
  br label %tailrec.else.9.i.i.us.5

tailrec.else.9.i.i.us.5:                          ; preds = %loop.header.i.i.us.5, %merge15.us7.4
  %indvars.iv.i.i.us.5 = phi i64 [ 0, %merge15.us7.4 ], [ %indvars.iv.next.i.i.us.5, %loop.header.i.i.us.5 ]
  %slot.i.i.i.us.5 = getelementptr inbounds nuw [4 x i8], ptr %source.i.i.i, i64 %indvars.iv.i.i.us.5
  %old.i.i.i.us.5 = load i32, ptr %slot.i.i.i.us.5, align 4
  %70 = icmp ne i32 %old.i.i.i.us.5, 5
  %71 = trunc nuw nsw i64 %indvars.iv.i.i.us.5 to i32
  %72 = sub i32 11, %71
  %73 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %72, i1 false)
  %74 = sub i32 5, %old.i.i.i.us.5
  %75 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %74, i1 false)
  %76 = icmp ne i32 %73, %75
  %brmerge.not.i.i.us.5 = select i1 %70, i1 %76, i1 false
  br i1 %brmerge.not.i.i.us.5, label %loop.header.i.i.us.5, label %merge15.us7.5

loop.header.i.i.us.5:                             ; preds = %tailrec.else.9.i.i.us.5
  %indvars.iv.next.i.i.us.5 = add nuw nsw i64 %indvars.iv.i.i.us.5, 1
  %exitcond.not.i.i.us.5 = icmp eq i64 %indvars.iv.next.i.i.us.5, %wide.trip.count.i.i
  br i1 %exitcond.not.i.i.us.5, label %then13.us.5, label %tailrec.else.9.i.i.us.5

then13.us.5:                                      ; preds = %loop.header.i.i.us.5
  store i32 5, ptr %slot.i, align 4
  br label %merge15.us7.5

merge15.us7.5:                                    ; preds = %tailrec.else.9.i.i.us.5, %then13.us.5
  %77 = phi i32 [ 1, %then13.us.5 ], [ 0, %tailrec.else.9.i.i.us.5 ]
  %78 = add nuw nsw i32 %77, %69
  br label %tailrec.else.9.i.i.us.6

tailrec.else.9.i.i.us.6:                          ; preds = %loop.header.i.i.us.6, %merge15.us7.5
  %indvars.iv.i.i.us.6 = phi i64 [ 0, %merge15.us7.5 ], [ %indvars.iv.next.i.i.us.6, %loop.header.i.i.us.6 ]
  %slot.i.i.i.us.6 = getelementptr inbounds nuw [4 x i8], ptr %source.i.i.i, i64 %indvars.iv.i.i.us.6
  %old.i.i.i.us.6 = load i32, ptr %slot.i.i.i.us.6, align 4
  %79 = icmp ne i32 %old.i.i.i.us.6, 6
  %80 = trunc nuw nsw i64 %indvars.iv.i.i.us.6 to i32
  %81 = sub i32 11, %80
  %82 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %81, i1 false)
  %83 = sub i32 6, %old.i.i.i.us.6
  %84 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %83, i1 false)
  %85 = icmp ne i32 %82, %84
  %brmerge.not.i.i.us.6 = select i1 %79, i1 %85, i1 false
  br i1 %brmerge.not.i.i.us.6, label %loop.header.i.i.us.6, label %merge15.us7.6

loop.header.i.i.us.6:                             ; preds = %tailrec.else.9.i.i.us.6
  %indvars.iv.next.i.i.us.6 = add nuw nsw i64 %indvars.iv.i.i.us.6, 1
  %exitcond.not.i.i.us.6 = icmp eq i64 %indvars.iv.next.i.i.us.6, %wide.trip.count.i.i
  br i1 %exitcond.not.i.i.us.6, label %then13.us.6, label %tailrec.else.9.i.i.us.6

then13.us.6:                                      ; preds = %loop.header.i.i.us.6
  store i32 6, ptr %slot.i, align 4
  br label %merge15.us7.6

merge15.us7.6:                                    ; preds = %tailrec.else.9.i.i.us.6, %then13.us.6
  %86 = phi i32 [ 1, %then13.us.6 ], [ 0, %tailrec.else.9.i.i.us.6 ]
  %87 = add nuw nsw i32 %86, %78
  br label %tailrec.else.9.i.i.us.7

tailrec.else.9.i.i.us.7:                          ; preds = %loop.header.i.i.us.7, %merge15.us7.6
  %indvars.iv.i.i.us.7 = phi i64 [ 0, %merge15.us7.6 ], [ %indvars.iv.next.i.i.us.7, %loop.header.i.i.us.7 ]
  %slot.i.i.i.us.7 = getelementptr inbounds nuw [4 x i8], ptr %source.i.i.i, i64 %indvars.iv.i.i.us.7
  %old.i.i.i.us.7 = load i32, ptr %slot.i.i.i.us.7, align 4
  %88 = icmp ne i32 %old.i.i.i.us.7, 7
  %89 = trunc nuw nsw i64 %indvars.iv.i.i.us.7 to i32
  %90 = sub i32 11, %89
  %91 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %90, i1 false)
  %92 = sub i32 7, %old.i.i.i.us.7
  %93 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %92, i1 false)
  %94 = icmp ne i32 %91, %93
  %brmerge.not.i.i.us.7 = select i1 %88, i1 %94, i1 false
  br i1 %brmerge.not.i.i.us.7, label %loop.header.i.i.us.7, label %merge15.us7.7

loop.header.i.i.us.7:                             ; preds = %tailrec.else.9.i.i.us.7
  %indvars.iv.next.i.i.us.7 = add nuw nsw i64 %indvars.iv.i.i.us.7, 1
  %exitcond.not.i.i.us.7 = icmp eq i64 %indvars.iv.next.i.i.us.7, %wide.trip.count.i.i
  br i1 %exitcond.not.i.i.us.7, label %then13.us.7, label %tailrec.else.9.i.i.us.7

then13.us.7:                                      ; preds = %loop.header.i.i.us.7
  store i32 7, ptr %slot.i, align 4
  br label %merge15.us7.7

merge15.us7.7:                                    ; preds = %tailrec.else.9.i.i.us.7, %then13.us.7
  %95 = phi i32 [ 1, %then13.us.7 ], [ 0, %tailrec.else.9.i.i.us.7 ]
  %96 = add nuw nsw i32 %95, %87
  br label %tailrec.else.9.i.i.us.8

tailrec.else.9.i.i.us.8:                          ; preds = %loop.header.i.i.us.8, %merge15.us7.7
  %indvars.iv.i.i.us.8 = phi i64 [ 0, %merge15.us7.7 ], [ %indvars.iv.next.i.i.us.8, %loop.header.i.i.us.8 ]
  %slot.i.i.i.us.8 = getelementptr inbounds nuw [4 x i8], ptr %source.i.i.i, i64 %indvars.iv.i.i.us.8
  %old.i.i.i.us.8 = load i32, ptr %slot.i.i.i.us.8, align 4
  %97 = icmp ne i32 %old.i.i.i.us.8, 8
  %98 = trunc nuw nsw i64 %indvars.iv.i.i.us.8 to i32
  %99 = sub i32 11, %98
  %100 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %99, i1 false)
  %101 = sub i32 8, %old.i.i.i.us.8
  %102 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %101, i1 false)
  %103 = icmp ne i32 %100, %102
  %brmerge.not.i.i.us.8 = select i1 %97, i1 %103, i1 false
  br i1 %brmerge.not.i.i.us.8, label %loop.header.i.i.us.8, label %merge15.us7.8

loop.header.i.i.us.8:                             ; preds = %tailrec.else.9.i.i.us.8
  %indvars.iv.next.i.i.us.8 = add nuw nsw i64 %indvars.iv.i.i.us.8, 1
  %exitcond.not.i.i.us.8 = icmp eq i64 %indvars.iv.next.i.i.us.8, %wide.trip.count.i.i
  br i1 %exitcond.not.i.i.us.8, label %then13.us.8, label %tailrec.else.9.i.i.us.8

then13.us.8:                                      ; preds = %loop.header.i.i.us.8
  store i32 8, ptr %slot.i, align 4
  br label %merge15.us7.8

merge15.us7.8:                                    ; preds = %tailrec.else.9.i.i.us.8, %then13.us.8
  %104 = phi i32 [ 1, %then13.us.8 ], [ 0, %tailrec.else.9.i.i.us.8 ]
  %105 = add nuw nsw i32 %104, %96
  br label %tailrec.else.9.i.i.us.9

tailrec.else.9.i.i.us.9:                          ; preds = %loop.header.i.i.us.9, %merge15.us7.8
  %indvars.iv.i.i.us.9 = phi i64 [ 0, %merge15.us7.8 ], [ %indvars.iv.next.i.i.us.9, %loop.header.i.i.us.9 ]
  %slot.i.i.i.us.9 = getelementptr inbounds nuw [4 x i8], ptr %source.i.i.i, i64 %indvars.iv.i.i.us.9
  %old.i.i.i.us.9 = load i32, ptr %slot.i.i.i.us.9, align 4
  %106 = icmp ne i32 %old.i.i.i.us.9, 9
  %107 = trunc nuw nsw i64 %indvars.iv.i.i.us.9 to i32
  %108 = sub i32 11, %107
  %109 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %108, i1 false)
  %110 = sub i32 9, %old.i.i.i.us.9
  %111 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %110, i1 false)
  %112 = icmp ne i32 %109, %111
  %brmerge.not.i.i.us.9 = select i1 %106, i1 %112, i1 false
  br i1 %brmerge.not.i.i.us.9, label %loop.header.i.i.us.9, label %merge15.us7.9

loop.header.i.i.us.9:                             ; preds = %tailrec.else.9.i.i.us.9
  %indvars.iv.next.i.i.us.9 = add nuw nsw i64 %indvars.iv.i.i.us.9, 1
  %exitcond.not.i.i.us.9 = icmp eq i64 %indvars.iv.next.i.i.us.9, %wide.trip.count.i.i
  br i1 %exitcond.not.i.i.us.9, label %then13.us.9, label %tailrec.else.9.i.i.us.9

then13.us.9:                                      ; preds = %loop.header.i.i.us.9
  store i32 9, ptr %slot.i, align 4
  br label %merge15.us7.9

merge15.us7.9:                                    ; preds = %tailrec.else.9.i.i.us.9, %then13.us.9
  %113 = phi i32 [ 1, %then13.us.9 ], [ 0, %tailrec.else.9.i.i.us.9 ]
  %114 = add nuw nsw i32 %113, %105
  br label %tailrec.else.9.i.i.us.10

tailrec.else.9.i.i.us.10:                         ; preds = %loop.header.i.i.us.10, %merge15.us7.9
  %indvars.iv.i.i.us.10 = phi i64 [ 0, %merge15.us7.9 ], [ %indvars.iv.next.i.i.us.10, %loop.header.i.i.us.10 ]
  %slot.i.i.i.us.10 = getelementptr inbounds nuw [4 x i8], ptr %source.i.i.i, i64 %indvars.iv.i.i.us.10
  %old.i.i.i.us.10 = load i32, ptr %slot.i.i.i.us.10, align 4
  %115 = icmp ne i32 %old.i.i.i.us.10, 10
  %116 = trunc nuw nsw i64 %indvars.iv.i.i.us.10 to i32
  %117 = sub i32 11, %116
  %118 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %117, i1 false)
  %119 = sub i32 10, %old.i.i.i.us.10
  %120 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %119, i1 false)
  %121 = icmp ne i32 %118, %120
  %brmerge.not.i.i.us.10 = select i1 %115, i1 %121, i1 false
  br i1 %brmerge.not.i.i.us.10, label %loop.header.i.i.us.10, label %merge15.us7.10

loop.header.i.i.us.10:                            ; preds = %tailrec.else.9.i.i.us.10
  %indvars.iv.next.i.i.us.10 = add nuw nsw i64 %indvars.iv.i.i.us.10, 1
  %exitcond.not.i.i.us.10 = icmp eq i64 %indvars.iv.next.i.i.us.10, %wide.trip.count.i.i
  br i1 %exitcond.not.i.i.us.10, label %then13.us.10, label %tailrec.else.9.i.i.us.10

then13.us.10:                                     ; preds = %loop.header.i.i.us.10
  store i32 10, ptr %slot.i, align 4
  br label %merge15.us7.10

merge15.us7.10:                                   ; preds = %tailrec.else.9.i.i.us.10, %then13.us.10
  %122 = phi i32 [ 1, %then13.us.10 ], [ 0, %tailrec.else.9.i.i.us.10 ]
  %123 = add nuw nsw i32 %122, %114
  br label %tailrec.else.9.i.i.us.11

tailrec.else.9.i.i.us.11:                         ; preds = %loop.header.i.i.us.11, %merge15.us7.10
  %indvars.iv.i.i.us.11 = phi i64 [ 0, %merge15.us7.10 ], [ %indvars.iv.next.i.i.us.11, %loop.header.i.i.us.11 ]
  %slot.i.i.i.us.11 = getelementptr inbounds nuw [4 x i8], ptr %source.i.i.i, i64 %indvars.iv.i.i.us.11
  %old.i.i.i.us.11 = load i32, ptr %slot.i.i.i.us.11, align 4
  %124 = icmp ne i32 %old.i.i.i.us.11, 11
  %125 = trunc nuw nsw i64 %indvars.iv.i.i.us.11 to i32
  %126 = sub i32 11, %125
  %127 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %126, i1 false)
  %128 = sub i32 11, %old.i.i.i.us.11
  %129 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %128, i1 false)
  %130 = icmp ne i32 %127, %129
  %brmerge.not.i.i.us.11 = select i1 %124, i1 %130, i1 false
  br i1 %brmerge.not.i.i.us.11, label %loop.header.i.i.us.11, label %merge15.us7.11

loop.header.i.i.us.11:                            ; preds = %tailrec.else.9.i.i.us.11
  %indvars.iv.next.i.i.us.11 = add nuw nsw i64 %indvars.iv.i.i.us.11, 1
  %exitcond.not.i.i.us.11 = icmp eq i64 %indvars.iv.next.i.i.us.11, %wide.trip.count.i.i
  br i1 %exitcond.not.i.i.us.11, label %then13.us.11, label %tailrec.else.9.i.i.us.11

then13.us.11:                                     ; preds = %loop.header.i.i.us.11
  store i32 11, ptr %slot.i, align 4
  br label %merge15.us7.11

merge15.us7.11:                                   ; preds = %tailrec.else.9.i.i.us.11, %then13.us.11
  %131 = phi i32 [ 1, %then13.us.11 ], [ 0, %tailrec.else.9.i.i.us.11 ]
  %132 = add nuw nsw i32 %131, %123
  br label %tailrec.then.11

tailrec.then.11:                                  ; preds = %merge15.11, %merge15.us7.11
  %.us-phi = phi i32 [ %132, %merge15.us7.11 ], [ %250, %merge15.11 ]
  %accumulator.ret.tr = add i32 %accumulator.tr, %.us-phi
  ret i32 %accumulator.ret.tr

loop.header.i.i:                                  ; preds = %tailrec.else.9.i.i
  %indvars.iv.next.i.i = add nuw nsw i64 %indvars.iv.i.i, 1
  %exitcond.not.i.i = icmp eq i64 %indvars.iv.next.i.i, %wide.trip.count.i.i
  br i1 %exitcond.not.i.i, label %then13, label %tailrec.else.9.i.i

tailrec.else.9.i.i:                               ; preds = %entry.split, %loop.header.i.i
  %indvars.iv.i.i = phi i64 [ %indvars.iv.next.i.i, %loop.header.i.i ], [ 0, %entry.split ]
  %slot.i.i.i = getelementptr inbounds nuw [4 x i8], ptr %source.i.i.i, i64 %indvars.iv.i.i
  %old.i.i.i = load i32, ptr %slot.i.i.i, align 4
  %133 = icmp ne i32 %old.i.i.i, 0
  %134 = trunc nuw nsw i64 %indvars.iv.i.i to i32
  %135 = sub i32 %.fr10, %134
  %136 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %135, i1 false)
  %137 = tail call i32 @llvm.abs.i32(i32 %old.i.i.i, i1 false)
  %138 = icmp ne i32 %136, %137
  %brmerge.not.i.i = select i1 %133, i1 %138, i1 false
  br i1 %brmerge.not.i.i, label %loop.header.i.i, label %merge15

then13:                                           ; preds = %loop.header.i.i
  store i32 0, ptr %slot.i, align 4
  %139 = tail call fastcc i32 @nqueens_solve_cols(%struct.Array %0, i32 %2)
  br label %merge15

merge15:                                          ; preds = %tailrec.else.9.i.i, %then13
  %140 = phi i32 [ %139, %then13 ], [ 0, %tailrec.else.9.i.i ]
  br label %tailrec.else.9.i.i.1

tailrec.else.9.i.i.1:                             ; preds = %loop.header.i.i.1, %merge15
  %indvars.iv.i.i.1 = phi i64 [ 0, %merge15 ], [ %indvars.iv.next.i.i.1, %loop.header.i.i.1 ]
  %slot.i.i.i.1 = getelementptr inbounds nuw [4 x i8], ptr %source.i.i.i, i64 %indvars.iv.i.i.1
  %old.i.i.i.1 = load i32, ptr %slot.i.i.i.1, align 4
  %141 = icmp ne i32 %old.i.i.i.1, 1
  %142 = trunc nuw nsw i64 %indvars.iv.i.i.1 to i32
  %143 = sub i32 %.fr10, %142
  %144 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %143, i1 false)
  %145 = sub i32 1, %old.i.i.i.1
  %146 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %145, i1 false)
  %147 = icmp ne i32 %144, %146
  %brmerge.not.i.i.1 = select i1 %141, i1 %147, i1 false
  br i1 %brmerge.not.i.i.1, label %loop.header.i.i.1, label %merge15.1

loop.header.i.i.1:                                ; preds = %tailrec.else.9.i.i.1
  %indvars.iv.next.i.i.1 = add nuw nsw i64 %indvars.iv.i.i.1, 1
  %exitcond.not.i.i.1 = icmp eq i64 %indvars.iv.next.i.i.1, %wide.trip.count.i.i
  br i1 %exitcond.not.i.i.1, label %then13.1, label %tailrec.else.9.i.i.1

then13.1:                                         ; preds = %loop.header.i.i.1
  store i32 1, ptr %slot.i, align 4
  %148 = tail call fastcc i32 @nqueens_solve_cols(%struct.Array %0, i32 %2)
  br label %merge15.1

merge15.1:                                        ; preds = %tailrec.else.9.i.i.1, %then13.1
  %149 = phi i32 [ %148, %then13.1 ], [ 0, %tailrec.else.9.i.i.1 ]
  %150 = add i32 %149, %140
  br label %tailrec.else.9.i.i.2

tailrec.else.9.i.i.2:                             ; preds = %loop.header.i.i.2, %merge15.1
  %indvars.iv.i.i.2 = phi i64 [ 0, %merge15.1 ], [ %indvars.iv.next.i.i.2, %loop.header.i.i.2 ]
  %slot.i.i.i.2 = getelementptr inbounds nuw [4 x i8], ptr %source.i.i.i, i64 %indvars.iv.i.i.2
  %old.i.i.i.2 = load i32, ptr %slot.i.i.i.2, align 4
  %151 = icmp ne i32 %old.i.i.i.2, 2
  %152 = trunc nuw nsw i64 %indvars.iv.i.i.2 to i32
  %153 = sub i32 %.fr10, %152
  %154 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %153, i1 false)
  %155 = sub i32 2, %old.i.i.i.2
  %156 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %155, i1 false)
  %157 = icmp ne i32 %154, %156
  %brmerge.not.i.i.2 = select i1 %151, i1 %157, i1 false
  br i1 %brmerge.not.i.i.2, label %loop.header.i.i.2, label %merge15.2

loop.header.i.i.2:                                ; preds = %tailrec.else.9.i.i.2
  %indvars.iv.next.i.i.2 = add nuw nsw i64 %indvars.iv.i.i.2, 1
  %exitcond.not.i.i.2 = icmp eq i64 %indvars.iv.next.i.i.2, %wide.trip.count.i.i
  br i1 %exitcond.not.i.i.2, label %then13.2, label %tailrec.else.9.i.i.2

then13.2:                                         ; preds = %loop.header.i.i.2
  store i32 2, ptr %slot.i, align 4
  %158 = tail call fastcc i32 @nqueens_solve_cols(%struct.Array %0, i32 %2)
  br label %merge15.2

merge15.2:                                        ; preds = %tailrec.else.9.i.i.2, %then13.2
  %159 = phi i32 [ %158, %then13.2 ], [ 0, %tailrec.else.9.i.i.2 ]
  %160 = add i32 %159, %150
  br label %tailrec.else.9.i.i.3

tailrec.else.9.i.i.3:                             ; preds = %loop.header.i.i.3, %merge15.2
  %indvars.iv.i.i.3 = phi i64 [ 0, %merge15.2 ], [ %indvars.iv.next.i.i.3, %loop.header.i.i.3 ]
  %slot.i.i.i.3 = getelementptr inbounds nuw [4 x i8], ptr %source.i.i.i, i64 %indvars.iv.i.i.3
  %old.i.i.i.3 = load i32, ptr %slot.i.i.i.3, align 4
  %161 = icmp ne i32 %old.i.i.i.3, 3
  %162 = trunc nuw nsw i64 %indvars.iv.i.i.3 to i32
  %163 = sub i32 %.fr10, %162
  %164 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %163, i1 false)
  %165 = sub i32 3, %old.i.i.i.3
  %166 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %165, i1 false)
  %167 = icmp ne i32 %164, %166
  %brmerge.not.i.i.3 = select i1 %161, i1 %167, i1 false
  br i1 %brmerge.not.i.i.3, label %loop.header.i.i.3, label %merge15.3

loop.header.i.i.3:                                ; preds = %tailrec.else.9.i.i.3
  %indvars.iv.next.i.i.3 = add nuw nsw i64 %indvars.iv.i.i.3, 1
  %exitcond.not.i.i.3 = icmp eq i64 %indvars.iv.next.i.i.3, %wide.trip.count.i.i
  br i1 %exitcond.not.i.i.3, label %then13.3, label %tailrec.else.9.i.i.3

then13.3:                                         ; preds = %loop.header.i.i.3
  store i32 3, ptr %slot.i, align 4
  %168 = tail call fastcc i32 @nqueens_solve_cols(%struct.Array %0, i32 %2)
  br label %merge15.3

merge15.3:                                        ; preds = %tailrec.else.9.i.i.3, %then13.3
  %169 = phi i32 [ %168, %then13.3 ], [ 0, %tailrec.else.9.i.i.3 ]
  %170 = add i32 %169, %160
  br label %tailrec.else.9.i.i.4

tailrec.else.9.i.i.4:                             ; preds = %loop.header.i.i.4, %merge15.3
  %indvars.iv.i.i.4 = phi i64 [ 0, %merge15.3 ], [ %indvars.iv.next.i.i.4, %loop.header.i.i.4 ]
  %slot.i.i.i.4 = getelementptr inbounds nuw [4 x i8], ptr %source.i.i.i, i64 %indvars.iv.i.i.4
  %old.i.i.i.4 = load i32, ptr %slot.i.i.i.4, align 4
  %171 = icmp ne i32 %old.i.i.i.4, 4
  %172 = trunc nuw nsw i64 %indvars.iv.i.i.4 to i32
  %173 = sub i32 %.fr10, %172
  %174 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %173, i1 false)
  %175 = sub i32 4, %old.i.i.i.4
  %176 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %175, i1 false)
  %177 = icmp ne i32 %174, %176
  %brmerge.not.i.i.4 = select i1 %171, i1 %177, i1 false
  br i1 %brmerge.not.i.i.4, label %loop.header.i.i.4, label %merge15.4

loop.header.i.i.4:                                ; preds = %tailrec.else.9.i.i.4
  %indvars.iv.next.i.i.4 = add nuw nsw i64 %indvars.iv.i.i.4, 1
  %exitcond.not.i.i.4 = icmp eq i64 %indvars.iv.next.i.i.4, %wide.trip.count.i.i
  br i1 %exitcond.not.i.i.4, label %then13.4, label %tailrec.else.9.i.i.4

then13.4:                                         ; preds = %loop.header.i.i.4
  store i32 4, ptr %slot.i, align 4
  %178 = tail call fastcc i32 @nqueens_solve_cols(%struct.Array %0, i32 %2)
  br label %merge15.4

merge15.4:                                        ; preds = %tailrec.else.9.i.i.4, %then13.4
  %179 = phi i32 [ %178, %then13.4 ], [ 0, %tailrec.else.9.i.i.4 ]
  %180 = add i32 %179, %170
  br label %tailrec.else.9.i.i.5

tailrec.else.9.i.i.5:                             ; preds = %loop.header.i.i.5, %merge15.4
  %indvars.iv.i.i.5 = phi i64 [ 0, %merge15.4 ], [ %indvars.iv.next.i.i.5, %loop.header.i.i.5 ]
  %slot.i.i.i.5 = getelementptr inbounds nuw [4 x i8], ptr %source.i.i.i, i64 %indvars.iv.i.i.5
  %old.i.i.i.5 = load i32, ptr %slot.i.i.i.5, align 4
  %181 = icmp ne i32 %old.i.i.i.5, 5
  %182 = trunc nuw nsw i64 %indvars.iv.i.i.5 to i32
  %183 = sub i32 %.fr10, %182
  %184 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %183, i1 false)
  %185 = sub i32 5, %old.i.i.i.5
  %186 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %185, i1 false)
  %187 = icmp ne i32 %184, %186
  %brmerge.not.i.i.5 = select i1 %181, i1 %187, i1 false
  br i1 %brmerge.not.i.i.5, label %loop.header.i.i.5, label %merge15.5

loop.header.i.i.5:                                ; preds = %tailrec.else.9.i.i.5
  %indvars.iv.next.i.i.5 = add nuw nsw i64 %indvars.iv.i.i.5, 1
  %exitcond.not.i.i.5 = icmp eq i64 %indvars.iv.next.i.i.5, %wide.trip.count.i.i
  br i1 %exitcond.not.i.i.5, label %then13.5, label %tailrec.else.9.i.i.5

then13.5:                                         ; preds = %loop.header.i.i.5
  store i32 5, ptr %slot.i, align 4
  %188 = tail call fastcc i32 @nqueens_solve_cols(%struct.Array %0, i32 %2)
  br label %merge15.5

merge15.5:                                        ; preds = %tailrec.else.9.i.i.5, %then13.5
  %189 = phi i32 [ %188, %then13.5 ], [ 0, %tailrec.else.9.i.i.5 ]
  %190 = add i32 %189, %180
  br label %tailrec.else.9.i.i.6

tailrec.else.9.i.i.6:                             ; preds = %loop.header.i.i.6, %merge15.5
  %indvars.iv.i.i.6 = phi i64 [ 0, %merge15.5 ], [ %indvars.iv.next.i.i.6, %loop.header.i.i.6 ]
  %slot.i.i.i.6 = getelementptr inbounds nuw [4 x i8], ptr %source.i.i.i, i64 %indvars.iv.i.i.6
  %old.i.i.i.6 = load i32, ptr %slot.i.i.i.6, align 4
  %191 = icmp ne i32 %old.i.i.i.6, 6
  %192 = trunc nuw nsw i64 %indvars.iv.i.i.6 to i32
  %193 = sub i32 %.fr10, %192
  %194 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %193, i1 false)
  %195 = sub i32 6, %old.i.i.i.6
  %196 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %195, i1 false)
  %197 = icmp ne i32 %194, %196
  %brmerge.not.i.i.6 = select i1 %191, i1 %197, i1 false
  br i1 %brmerge.not.i.i.6, label %loop.header.i.i.6, label %merge15.6

loop.header.i.i.6:                                ; preds = %tailrec.else.9.i.i.6
  %indvars.iv.next.i.i.6 = add nuw nsw i64 %indvars.iv.i.i.6, 1
  %exitcond.not.i.i.6 = icmp eq i64 %indvars.iv.next.i.i.6, %wide.trip.count.i.i
  br i1 %exitcond.not.i.i.6, label %then13.6, label %tailrec.else.9.i.i.6

then13.6:                                         ; preds = %loop.header.i.i.6
  store i32 6, ptr %slot.i, align 4
  %198 = tail call fastcc i32 @nqueens_solve_cols(%struct.Array %0, i32 %2)
  br label %merge15.6

merge15.6:                                        ; preds = %tailrec.else.9.i.i.6, %then13.6
  %199 = phi i32 [ %198, %then13.6 ], [ 0, %tailrec.else.9.i.i.6 ]
  %200 = add i32 %199, %190
  br label %tailrec.else.9.i.i.7

tailrec.else.9.i.i.7:                             ; preds = %loop.header.i.i.7, %merge15.6
  %indvars.iv.i.i.7 = phi i64 [ 0, %merge15.6 ], [ %indvars.iv.next.i.i.7, %loop.header.i.i.7 ]
  %slot.i.i.i.7 = getelementptr inbounds nuw [4 x i8], ptr %source.i.i.i, i64 %indvars.iv.i.i.7
  %old.i.i.i.7 = load i32, ptr %slot.i.i.i.7, align 4
  %201 = icmp ne i32 %old.i.i.i.7, 7
  %202 = trunc nuw nsw i64 %indvars.iv.i.i.7 to i32
  %203 = sub i32 %.fr10, %202
  %204 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %203, i1 false)
  %205 = sub i32 7, %old.i.i.i.7
  %206 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %205, i1 false)
  %207 = icmp ne i32 %204, %206
  %brmerge.not.i.i.7 = select i1 %201, i1 %207, i1 false
  br i1 %brmerge.not.i.i.7, label %loop.header.i.i.7, label %merge15.7

loop.header.i.i.7:                                ; preds = %tailrec.else.9.i.i.7
  %indvars.iv.next.i.i.7 = add nuw nsw i64 %indvars.iv.i.i.7, 1
  %exitcond.not.i.i.7 = icmp eq i64 %indvars.iv.next.i.i.7, %wide.trip.count.i.i
  br i1 %exitcond.not.i.i.7, label %then13.7, label %tailrec.else.9.i.i.7

then13.7:                                         ; preds = %loop.header.i.i.7
  store i32 7, ptr %slot.i, align 4
  %208 = tail call fastcc i32 @nqueens_solve_cols(%struct.Array %0, i32 %2)
  br label %merge15.7

merge15.7:                                        ; preds = %tailrec.else.9.i.i.7, %then13.7
  %209 = phi i32 [ %208, %then13.7 ], [ 0, %tailrec.else.9.i.i.7 ]
  %210 = add i32 %209, %200
  br label %tailrec.else.9.i.i.8

tailrec.else.9.i.i.8:                             ; preds = %loop.header.i.i.8, %merge15.7
  %indvars.iv.i.i.8 = phi i64 [ 0, %merge15.7 ], [ %indvars.iv.next.i.i.8, %loop.header.i.i.8 ]
  %slot.i.i.i.8 = getelementptr inbounds nuw [4 x i8], ptr %source.i.i.i, i64 %indvars.iv.i.i.8
  %old.i.i.i.8 = load i32, ptr %slot.i.i.i.8, align 4
  %211 = icmp ne i32 %old.i.i.i.8, 8
  %212 = trunc nuw nsw i64 %indvars.iv.i.i.8 to i32
  %213 = sub i32 %.fr10, %212
  %214 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %213, i1 false)
  %215 = sub i32 8, %old.i.i.i.8
  %216 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %215, i1 false)
  %217 = icmp ne i32 %214, %216
  %brmerge.not.i.i.8 = select i1 %211, i1 %217, i1 false
  br i1 %brmerge.not.i.i.8, label %loop.header.i.i.8, label %merge15.8

loop.header.i.i.8:                                ; preds = %tailrec.else.9.i.i.8
  %indvars.iv.next.i.i.8 = add nuw nsw i64 %indvars.iv.i.i.8, 1
  %exitcond.not.i.i.8 = icmp eq i64 %indvars.iv.next.i.i.8, %wide.trip.count.i.i
  br i1 %exitcond.not.i.i.8, label %then13.8, label %tailrec.else.9.i.i.8

then13.8:                                         ; preds = %loop.header.i.i.8
  store i32 8, ptr %slot.i, align 4
  %218 = tail call fastcc i32 @nqueens_solve_cols(%struct.Array %0, i32 %2)
  br label %merge15.8

merge15.8:                                        ; preds = %tailrec.else.9.i.i.8, %then13.8
  %219 = phi i32 [ %218, %then13.8 ], [ 0, %tailrec.else.9.i.i.8 ]
  %220 = add i32 %219, %210
  br label %tailrec.else.9.i.i.9

tailrec.else.9.i.i.9:                             ; preds = %loop.header.i.i.9, %merge15.8
  %indvars.iv.i.i.9 = phi i64 [ 0, %merge15.8 ], [ %indvars.iv.next.i.i.9, %loop.header.i.i.9 ]
  %slot.i.i.i.9 = getelementptr inbounds nuw [4 x i8], ptr %source.i.i.i, i64 %indvars.iv.i.i.9
  %old.i.i.i.9 = load i32, ptr %slot.i.i.i.9, align 4
  %221 = icmp ne i32 %old.i.i.i.9, 9
  %222 = trunc nuw nsw i64 %indvars.iv.i.i.9 to i32
  %223 = sub i32 %.fr10, %222
  %224 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %223, i1 false)
  %225 = sub i32 9, %old.i.i.i.9
  %226 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %225, i1 false)
  %227 = icmp ne i32 %224, %226
  %brmerge.not.i.i.9 = select i1 %221, i1 %227, i1 false
  br i1 %brmerge.not.i.i.9, label %loop.header.i.i.9, label %merge15.9

loop.header.i.i.9:                                ; preds = %tailrec.else.9.i.i.9
  %indvars.iv.next.i.i.9 = add nuw nsw i64 %indvars.iv.i.i.9, 1
  %exitcond.not.i.i.9 = icmp eq i64 %indvars.iv.next.i.i.9, %wide.trip.count.i.i
  br i1 %exitcond.not.i.i.9, label %then13.9, label %tailrec.else.9.i.i.9

then13.9:                                         ; preds = %loop.header.i.i.9
  store i32 9, ptr %slot.i, align 4
  %228 = tail call fastcc i32 @nqueens_solve_cols(%struct.Array %0, i32 %2)
  br label %merge15.9

merge15.9:                                        ; preds = %tailrec.else.9.i.i.9, %then13.9
  %229 = phi i32 [ %228, %then13.9 ], [ 0, %tailrec.else.9.i.i.9 ]
  %230 = add i32 %229, %220
  br label %tailrec.else.9.i.i.10

tailrec.else.9.i.i.10:                            ; preds = %loop.header.i.i.10, %merge15.9
  %indvars.iv.i.i.10 = phi i64 [ 0, %merge15.9 ], [ %indvars.iv.next.i.i.10, %loop.header.i.i.10 ]
  %slot.i.i.i.10 = getelementptr inbounds nuw [4 x i8], ptr %source.i.i.i, i64 %indvars.iv.i.i.10
  %old.i.i.i.10 = load i32, ptr %slot.i.i.i.10, align 4
  %231 = icmp ne i32 %old.i.i.i.10, 10
  %232 = trunc nuw nsw i64 %indvars.iv.i.i.10 to i32
  %233 = sub i32 %.fr10, %232
  %234 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %233, i1 false)
  %235 = sub i32 10, %old.i.i.i.10
  %236 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %235, i1 false)
  %237 = icmp ne i32 %234, %236
  %brmerge.not.i.i.10 = select i1 %231, i1 %237, i1 false
  br i1 %brmerge.not.i.i.10, label %loop.header.i.i.10, label %merge15.10

loop.header.i.i.10:                               ; preds = %tailrec.else.9.i.i.10
  %indvars.iv.next.i.i.10 = add nuw nsw i64 %indvars.iv.i.i.10, 1
  %exitcond.not.i.i.10 = icmp eq i64 %indvars.iv.next.i.i.10, %wide.trip.count.i.i
  br i1 %exitcond.not.i.i.10, label %then13.10, label %tailrec.else.9.i.i.10

then13.10:                                        ; preds = %loop.header.i.i.10
  store i32 10, ptr %slot.i, align 4
  %238 = tail call fastcc i32 @nqueens_solve_cols(%struct.Array %0, i32 %2)
  br label %merge15.10

merge15.10:                                       ; preds = %tailrec.else.9.i.i.10, %then13.10
  %239 = phi i32 [ %238, %then13.10 ], [ 0, %tailrec.else.9.i.i.10 ]
  %240 = add i32 %239, %230
  br label %tailrec.else.9.i.i.11

tailrec.else.9.i.i.11:                            ; preds = %loop.header.i.i.11, %merge15.10
  %indvars.iv.i.i.11 = phi i64 [ 0, %merge15.10 ], [ %indvars.iv.next.i.i.11, %loop.header.i.i.11 ]
  %slot.i.i.i.11 = getelementptr inbounds nuw [4 x i8], ptr %source.i.i.i, i64 %indvars.iv.i.i.11
  %old.i.i.i.11 = load i32, ptr %slot.i.i.i.11, align 4
  %241 = icmp ne i32 %old.i.i.i.11, 11
  %242 = trunc nuw nsw i64 %indvars.iv.i.i.11 to i32
  %243 = sub i32 %.fr10, %242
  %244 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %243, i1 false)
  %245 = sub i32 11, %old.i.i.i.11
  %246 = tail call range(i32 0, -2147483647) i32 @llvm.abs.i32(i32 %245, i1 false)
  %247 = icmp ne i32 %244, %246
  %brmerge.not.i.i.11 = select i1 %241, i1 %247, i1 false
  br i1 %brmerge.not.i.i.11, label %loop.header.i.i.11, label %merge15.11

loop.header.i.i.11:                               ; preds = %tailrec.else.9.i.i.11
  %indvars.iv.next.i.i.11 = add nuw nsw i64 %indvars.iv.i.i.11, 1
  %exitcond.not.i.i.11 = icmp eq i64 %indvars.iv.next.i.i.11, %wide.trip.count.i.i
  br i1 %exitcond.not.i.i.11, label %then13.11, label %tailrec.else.9.i.i.11

then13.11:                                        ; preds = %loop.header.i.i.11
  store i32 11, ptr %slot.i, align 4
  %248 = tail call fastcc i32 @nqueens_solve_cols(%struct.Array %0, i32 %2)
  br label %merge15.11

merge15.11:                                       ; preds = %tailrec.else.9.i.i.11, %then13.11
  %249 = phi i32 [ %248, %then13.11 ], [ 0, %tailrec.else.9.i.i.11 ]
  %250 = add i32 %249, %240
  br label %tailrec.then.11
}

; Function Attrs: inlinehint nounwind
define internal fastcc { i32, ptr } @nqueens__anon_137(i32 %0) unnamed_addr #1 {
entry:
  %1 = alloca [10 x i8], align 1
  %2 = alloca [12 x i8], align 1
  call void @llvm.lifetime.start.p0(ptr nonnull %2) #13
  call void @llvm.lifetime.start.p0(ptr nonnull %1) #13
  %3 = icmp slt i32 %0, 0
  br i1 %3, label %4, label %7

4:                                                ; preds = %entry
  %5 = getelementptr inbounds nuw i8, ptr %2, i64 1
  store i8 45, ptr %2, align 1, !tbaa !10
  %6 = sub i32 0, %0
  br label %7

7:                                                ; preds = %4, %entry
  %8 = phi ptr [ %5, %4 ], [ %2, %entry ]
  %9 = phi i64 [ 1, %4 ], [ 0, %entry ]
  %10 = phi i32 [ %6, %4 ], [ %0, %entry ]
  br label %11

11:                                               ; preds = %11, %7
  %12 = phi i32 [ %10, %7 ], [ %14, %11 ]
  %13 = phi i64 [ 0, %7 ], [ %19, %11 ]
  %14 = udiv i32 %12, 10
  %15 = mul i32 %14, 246
  %16 = add i32 %15, %12
  %17 = trunc i32 %16 to i8
  %18 = add i8 %17, 48
  %19 = add i64 %13, 1
  %20 = getelementptr inbounds nuw i8, ptr %1, i64 %13
  store i8 %18, ptr %20, align 1, !tbaa !10
  %21 = icmp ult i32 %12, 10
  br i1 %21, label %22, label %11, !llvm.loop !11

22:                                               ; preds = %11
  %23 = add i64 %19, %9
  %24 = icmp ugt i64 %23, 11
  br i1 %24, label %.loopexit.i, label %25

25:                                               ; preds = %22
  %26 = icmp eq i64 %19, 0
  br i1 %26, label %.loopexit.i, label %27

27:                                               ; preds = %25
  %28 = icmp ult i64 %19, 8
  br i1 %28, label %.preheader, label %29

29:                                               ; preds = %27
  %30 = icmp ult i64 %19, 64
  br i1 %30, label %62, label %31

31:                                               ; preds = %29
  %32 = and i64 %19, -64
  br label %33

33:                                               ; preds = %33, %31
  %34 = phi i64 [ 0, %31 ], [ %53, %33 ]
  %35 = sub i64 %13, %34
  %36 = getelementptr inbounds nuw i8, ptr %1, i64 %35
  %37 = getelementptr inbounds i8, ptr %36, i64 -15
  %38 = getelementptr inbounds i8, ptr %36, i64 -31
  %39 = getelementptr inbounds i8, ptr %36, i64 -47
  %40 = getelementptr inbounds i8, ptr %36, i64 -63
  %41 = load <16 x i8>, ptr %37, align 1, !tbaa !10
  %42 = load <16 x i8>, ptr %38, align 1, !tbaa !10
  %43 = load <16 x i8>, ptr %39, align 1, !tbaa !10
  %44 = load <16 x i8>, ptr %40, align 1, !tbaa !10
  %45 = shufflevector <16 x i8> %41, <16 x i8> poison, <16 x i32> <i32 15, i32 14, i32 13, i32 12, i32 11, i32 10, i32 9, i32 8, i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %46 = shufflevector <16 x i8> %42, <16 x i8> poison, <16 x i32> <i32 15, i32 14, i32 13, i32 12, i32 11, i32 10, i32 9, i32 8, i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %47 = shufflevector <16 x i8> %43, <16 x i8> poison, <16 x i32> <i32 15, i32 14, i32 13, i32 12, i32 11, i32 10, i32 9, i32 8, i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %48 = shufflevector <16 x i8> %44, <16 x i8> poison, <16 x i32> <i32 15, i32 14, i32 13, i32 12, i32 11, i32 10, i32 9, i32 8, i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %49 = getelementptr inbounds nuw i8, ptr %8, i64 %34
  %50 = getelementptr inbounds nuw i8, ptr %49, i64 16
  %51 = getelementptr inbounds nuw i8, ptr %49, i64 32
  %52 = getelementptr inbounds nuw i8, ptr %49, i64 48
  store <16 x i8> %45, ptr %49, align 1, !tbaa !10
  store <16 x i8> %46, ptr %50, align 1, !tbaa !10
  store <16 x i8> %47, ptr %51, align 1, !tbaa !10
  store <16 x i8> %48, ptr %52, align 1, !tbaa !10
  %53 = add nuw i64 %34, 64
  %54 = icmp eq i64 %53, %32
  br i1 %54, label %55, label %33, !llvm.loop !13

55:                                               ; preds = %33
  %56 = or disjoint i64 %32, %9
  %57 = icmp eq i64 %19, %32
  br i1 %57, label %.loopexit.i, label %58

58:                                               ; preds = %55
  %59 = and i64 %19, 63
  %60 = and i64 %19, 56
  %61 = icmp eq i64 %60, 0
  br i1 %61, label %.preheader, label %62, !prof !16

62:                                               ; preds = %58, %29
  %63 = phi i64 [ %32, %58 ], [ 0, %29 ]
  %64 = and i64 %19, -8
  br label %65

65:                                               ; preds = %65, %62
  %66 = phi i64 [ %63, %62 ], [ %73, %65 ]
  %67 = sub i64 %13, %66
  %68 = getelementptr inbounds nuw i8, ptr %1, i64 %67
  %69 = getelementptr inbounds i8, ptr %68, i64 -7
  %70 = load <8 x i8>, ptr %69, align 1, !tbaa !10
  %71 = shufflevector <8 x i8> %70, <8 x i8> poison, <8 x i32> <i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %72 = getelementptr inbounds nuw i8, ptr %8, i64 %66
  store <8 x i8> %71, ptr %72, align 1, !tbaa !10
  %73 = add nuw i64 %66, 8
  %74 = icmp eq i64 %73, %64
  br i1 %74, label %75, label %65, !llvm.loop !17

75:                                               ; preds = %65
  %76 = and i64 %19, 7
  %77 = or disjoint i64 %64, %9
  %78 = icmp eq i64 %19, %64
  br i1 %78, label %.loopexit.i, label %.preheader

.preheader:                                       ; preds = %75, %58, %27
  %.ph = phi i64 [ %76, %75 ], [ %59, %58 ], [ %19, %27 ]
  %.ph5 = phi i64 [ %77, %75 ], [ %56, %58 ], [ %9, %27 ]
  br label %79

79:                                               ; preds = %.preheader, %79
  %80 = phi i64 [ %82, %79 ], [ %.ph, %.preheader ]
  %81 = phi i64 [ %85, %79 ], [ %.ph5, %.preheader ]
  %82 = add i64 %80, -1
  %83 = getelementptr inbounds nuw i8, ptr %1, i64 %82
  %84 = load i8, ptr %83, align 1, !tbaa !10
  %85 = add i64 %81, 1
  %86 = getelementptr inbounds nuw i8, ptr %2, i64 %81
  store i8 %84, ptr %86, align 1, !tbaa !10
  %87 = icmp eq i64 %82, 0
  br i1 %87, label %.loopexit.i, label %79, !llvm.loop !18

.loopexit.i:                                      ; preds = %79, %75, %55, %25, %22
  %88 = phi i64 [ 0, %22 ], [ %9, %25 ], [ %77, %75 ], [ %56, %55 ], [ %85, %79 ]
  call void @llvm.lifetime.end.p0(ptr nonnull %1) #13
  %89 = add i64 %88, 1
  %90 = tail call ptr @malloc(i64 noundef %89) #14
  %91 = icmp eq ptr %90, null
  br i1 %91, label %92, label %int_to_str.exit

92:                                               ; preds = %.loopexit.i
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

int_to_str.exit:                                  ; preds = %.loopexit.i
  call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %90, ptr noundef nonnull align 1 %2, i64 noundef %88, i1 noundef false) #13
  %93 = getelementptr inbounds nuw i8, ptr %90, i64 %88
  store i8 0, ptr %93, align 1, !tbaa !10
  call void @llvm.lifetime.end.p0(ptr nonnull %2) #13
  %.sroa.0.sroa.0.0.extract.trunc = trunc i64 %88 to i32
  %newret = insertvalue { i32, ptr } poison, i32 %.sroa.0.sroa.0.0.extract.trunc, 0
  %newret2 = insertvalue { i32, ptr } %newret, ptr %90, 1
  ret { i32, ptr } %newret2
}

; Function Attrs: nounwind
define noundef i32 @main(i32 %0, ptr nofree readnone captures(none) %1) local_unnamed_addr #2 {
entry:
  %calloc.i.i = tail call dereferenceable_or_null(48) ptr @calloc(i64 1, i64 48)
  %2 = icmp eq ptr %calloc.i.i, null
  br i1 %2, label %3, label %nqueens_array_new__instance_22.exit.i

3:                                                ; preds = %entry
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

nqueens_array_new__instance_22.exit.i:            ; preds = %entry
  %array.i.i.i = insertvalue %struct.Array { i32 12, ptr undef }, ptr %calloc.i.i, 1
  %4 = tail call fastcc i32 @nqueens_solve_cols(%struct.Array %array.i.i.i, i32 0)
  %5 = tail call fastcc { i32, ptr } @nqueens__anon_137(i32 12)
  %newret77 = extractvalue { i32, ptr } %5, 0
  %newret79 = extractvalue { i32, ptr } %5, 1
  %6 = tail call fastcc { i32, ptr } @nqueens__anon_137(i32 %4)
  %newret75 = extractvalue { i32, ptr } %6, 1
  %.not.i = icmp eq ptr %newret75, null
  br i1 %.not.i, label %7, label %11

7:                                                ; preds = %nqueens_array_new__instance_22.exit.i
  %8 = tail call dereferenceable_or_null(10) ptr @malloc(i64 noundef 10) #14
  %9 = icmp eq ptr %8, null
  br i1 %9, label %10, label %nqueens__anon_138.exit.i.thread

10:                                               ; preds = %7
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

11:                                               ; preds = %nqueens_array_new__instance_22.exit.i
  %newret = extractvalue { i32, ptr } %6, 0
  %12 = sext i32 %newret to i64
  %13 = add nsw i64 %12, 9
  %14 = icmp ugt i64 %13, 2147483647
  br i1 %14, label %15, label %16

15:                                               ; preds = %11
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.32)
  unreachable

16:                                               ; preds = %11
  %17 = add nsw i64 %12, 10
  %18 = tail call ptr @malloc(i64 noundef %17) #14
  %19 = icmp eq ptr %18, null
  br i1 %19, label %20, label %nqueens__anon_138.exit.i

20:                                               ; preds = %16
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

nqueens__anon_138.exit.i:                         ; preds = %16
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 dereferenceable(9) %18, ptr noundef nonnull align 1 dereferenceable(9) @str.1, i64 noundef 9, i1 noundef false) #13
  %21 = getelementptr inbounds nuw i8, ptr %18, i64 9
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %21, ptr noundef nonnull align 1 %newret75, i64 noundef %12, i1 noundef false) #13
  %22 = getelementptr inbounds nuw i8, ptr %18, i64 %13
  store i8 0, ptr %22, align 1, !tbaa !10
  tail call void @free(ptr noundef nonnull %newret75)
  %.not = icmp eq ptr %newret79, null
  br i1 %.not, label %24, label %30

nqueens__anon_138.exit.i.thread:                  ; preds = %7
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 dereferenceable(9) %8, ptr noundef nonnull align 1 dereferenceable(9) @str.1, i64 noundef 9, i1 noundef false) #13
  %23 = getelementptr inbounds nuw i8, ptr %8, i64 9
  store i8 0, ptr %23, align 1, !tbaa !10
  %.not38 = icmp eq ptr %newret79, null
  br i1 %.not38, label %.thread, label %30

24:                                               ; preds = %nqueens__anon_138.exit.i
  %.not1 = icmp eq i64 %13, 0
  br i1 %.not1, label %44, label %.thread

.thread:                                          ; preds = %nqueens__anon_138.exit.i.thread, %24
  %25 = phi ptr [ %18, %24 ], [ %8, %nqueens__anon_138.exit.i.thread ]
  %.sroa.0.0.insert.ext.i.i4454 = phi i64 [ %13, %24 ], [ 9, %nqueens__anon_138.exit.i.thread ]
  %26 = add nuw nsw i64 %.sroa.0.0.insert.ext.i.i4454, 1
  %27 = tail call ptr @malloc(i64 noundef %26) #14
  %28 = icmp eq ptr %27, null
  br i1 %28, label %29, label %nqueens__anon_138.exit3.i

29:                                               ; preds = %.thread
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

30:                                               ; preds = %nqueens__anon_138.exit.i.thread, %nqueens__anon_138.exit.i
  %31 = phi ptr [ %8, %nqueens__anon_138.exit.i.thread ], [ %18, %nqueens__anon_138.exit.i ]
  %.pn.i40 = phi i64 [ 9, %nqueens__anon_138.exit.i.thread ], [ %13, %nqueens__anon_138.exit.i ]
  %32 = sext i32 %newret77 to i64
  %33 = add nsw i64 %.pn.i40, %32
  %34 = icmp ugt i64 %33, 2147483647
  br i1 %34, label %35, label %36

35:                                               ; preds = %30
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.32)
  unreachable

36:                                               ; preds = %30
  %37 = add nuw nsw i64 %33, 1
  %38 = tail call ptr @malloc(i64 noundef %37) #14
  %39 = icmp eq ptr %38, null
  br i1 %39, label %40, label %nqueens__anon_138.exit3.i.thread

40:                                               ; preds = %36
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

nqueens__anon_138.exit3.i.thread:                 ; preds = %36
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %38, ptr noundef nonnull align 1 %newret79, i64 noundef %32, i1 noundef false) #13
  %41 = getelementptr inbounds i8, ptr %38, i64 %32
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %41, ptr noundef nonnull align 1 %31, i64 noundef %.pn.i40, i1 noundef false) #13
  %42 = getelementptr inbounds nuw i8, ptr %38, i64 %33
  store i8 0, ptr %42, align 1, !tbaa !10
  tail call void @free(ptr noundef nonnull %31)
  br label %49

nqueens__anon_138.exit3.i:                        ; preds = %.thread
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 dereferenceable(1) %27, ptr noundef nonnull align 1 dereferenceable(1) %25, i64 noundef %.sroa.0.0.insert.ext.i.i4454, i1 noundef false) #13
  %43 = getelementptr inbounds nuw i8, ptr %27, i64 %.sroa.0.0.insert.ext.i.i4454
  store i8 0, ptr %43, align 1, !tbaa !10
  br label %49

44:                                               ; preds = %24
  tail call void @free(ptr noundef nonnull %18)
  %45 = tail call dereferenceable_or_null(15) ptr @malloc(i64 noundef 15) #14
  %46 = icmp eq ptr %45, null
  br i1 %46, label %47, label %nqueens_op.plus_plus.2.exit10.thread.i

47:                                               ; preds = %44
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

nqueens_op.plus_plus.2.exit10.thread.i:           ; preds = %44
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 dereferenceable(14) %45, ptr noundef nonnull align 1 dereferenceable(14) @str.0, i64 noundef 14, i1 noundef false) #13
  %48 = getelementptr inbounds nuw i8, ptr %45, i64 14
  store i8 0, ptr %48, align 1, !tbaa !10
  br label %nqueens__anon_138.exit12.i

49:                                               ; preds = %nqueens__anon_138.exit3.i, %nqueens__anon_138.exit3.i.thread
  %.sink = phi ptr [ %25, %nqueens__anon_138.exit3.i ], [ %newret79, %nqueens__anon_138.exit3.i.thread ]
  %.sroa.0.sroa.0.0.extract.trunc.i.i6063 = phi i64 [ %.sroa.0.0.insert.ext.i.i4454, %nqueens__anon_138.exit3.i ], [ %33, %nqueens__anon_138.exit3.i.thread ]
  %50 = phi ptr [ %27, %nqueens__anon_138.exit3.i ], [ %38, %nqueens__anon_138.exit3.i.thread ]
  tail call void @free(ptr noundef nonnull %.sink)
  %51 = add nuw nsw i64 %.sroa.0.sroa.0.0.extract.trunc.i.i6063, 14
  %52 = icmp samesign ugt i64 %.sroa.0.sroa.0.0.extract.trunc.i.i6063, 2147483633
  br i1 %52, label %53, label %54

53:                                               ; preds = %49
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.32)
  unreachable

54:                                               ; preds = %49
  %55 = add nuw nsw i64 %.sroa.0.sroa.0.0.extract.trunc.i.i6063, 15
  %56 = tail call ptr @malloc(i64 noundef %55) #14
  %57 = icmp eq ptr %56, null
  br i1 %57, label %58, label %59

58:                                               ; preds = %54
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

59:                                               ; preds = %54
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 dereferenceable(14) %56, ptr noundef nonnull align 1 dereferenceable(14) @str.0, i64 noundef 14, i1 noundef false) #13
  %60 = getelementptr inbounds nuw i8, ptr %56, i64 14
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %60, ptr noundef nonnull align 1 %50, i64 noundef %.sroa.0.sroa.0.0.extract.trunc.i.i6063, i1 noundef false) #13
  %61 = getelementptr inbounds nuw i8, ptr %56, i64 %51
  store i8 0, ptr %61, align 1, !tbaa !10
  tail call void @free(ptr noundef nonnull %50)
  br label %nqueens__anon_138.exit12.i

nqueens__anon_138.exit12.i:                       ; preds = %59, %nqueens_op.plus_plus.2.exit10.thread.i
  %62 = phi ptr [ %45, %nqueens_op.plus_plus.2.exit10.thread.i ], [ %56, %59 ]
  %.sroa.0.sroa.0.0.extract.trunc.i.i721.i = phi i64 [ 14, %nqueens_op.plus_plus.2.exit10.thread.i ], [ %51, %59 ]
  %63 = load ptr, ptr @stdout_buffer, align 8, !tbaa !19
  %64 = icmp eq ptr %63, null
  br i1 %64, label %65, label %76

65:                                               ; preds = %nqueens__anon_138.exit12.i
  %66 = tail call dereferenceable_or_null(32) ptr @malloc(i64 noundef 32) #14
  %67 = icmp eq ptr %66, null
  br i1 %67, label %68, label %69

68:                                               ; preds = %65
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

69:                                               ; preds = %65
  store <2 x i64> <i64 8192, i64 0>, ptr %66, align 8, !tbaa !21
  %70 = getelementptr inbounds nuw i8, ptr %66, i64 24
  store i32 1, ptr %70, align 8, !tbaa !23
  %71 = tail call dereferenceable_or_null(8192) ptr @malloc(i64 noundef 8192) #14
  %72 = getelementptr inbounds nuw i8, ptr %66, i64 16
  store ptr %71, ptr %72, align 8, !tbaa !26
  %73 = icmp eq ptr %71, null
  br i1 %73, label %74, label %75

74:                                               ; preds = %69
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

75:                                               ; preds = %69
  store ptr %66, ptr @stdout_buffer, align 8, !tbaa !19
  br label %76

76:                                               ; preds = %nqueens__anon_138.exit12.i, %75
  %77 = phi ptr [ %66, %75 ], [ %63, %nqueens__anon_138.exit12.i ]
  %78 = getelementptr inbounds nuw i8, ptr %77, i64 8
  %79 = getelementptr inbounds nuw i8, ptr %77, i64 16
  %80 = getelementptr inbounds nuw i8, ptr %77, i64 24
  %81 = load i64, ptr %78, align 8, !tbaa !27
  br label %82

82:                                               ; preds = %98, %76
  %83 = phi i64 [ %106, %98 ], [ %81, %76 ]
  %84 = phi i64 [ %108, %98 ], [ %.sroa.0.sroa.0.0.extract.trunc.i.i721.i, %76 ]
  %85 = phi ptr [ %107, %98 ], [ %62, %76 ]
  %86 = load i64, ptr %77, align 8, !tbaa !28
  %87 = icmp eq i64 %83, %86
  %88 = load ptr, ptr %79, align 8, !tbaa !26
  br i1 %87, label %89, label %98

89:                                               ; preds = %82
  %90 = icmp eq ptr %88, null
  %91 = icmp eq i64 %83, 0
  %92 = or i1 %91, %90
  br i1 %92, label %98, label %93

93:                                               ; preds = %89
  %94 = load i32, ptr %80, align 8, !tbaa !23
  %95 = tail call i64 @"\01_write"(i32 noundef %94, ptr noundef nonnull %88, i64 noundef %83) #13
  store i64 0, ptr %78, align 8, !tbaa !27
  %96 = load i64, ptr %77, align 8, !tbaa !28
  %97 = load ptr, ptr %79, align 8, !tbaa !26
  br label %98

98:                                               ; preds = %93, %89, %82
  %99 = phi ptr [ %97, %93 ], [ %88, %89 ], [ %88, %82 ]
  %100 = phi i64 [ 0, %93 ], [ %83, %89 ], [ %83, %82 ]
  %101 = phi i64 [ %96, %93 ], [ %83, %89 ], [ %86, %82 ]
  %102 = sub i64 %101, %100
  %103 = tail call i64 @llvm.umin.i64(i64 %84, i64 %102)
  %104 = getelementptr inbounds nuw i8, ptr %99, i64 %100
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef align 1 %104, ptr noundef align 1 %85, i64 noundef %103, i1 noundef false) #13
  %105 = load i64, ptr %78, align 8, !tbaa !27
  %106 = add i64 %105, %103
  store i64 %106, ptr %78, align 8, !tbaa !27
  %107 = getelementptr inbounds nuw i8, ptr %85, i64 %103
  %108 = sub i64 %84, %103
  %109 = icmp eq i64 %108, 0
  br i1 %109, label %.loopexit10.i.i.i, label %82

.loopexit10.i.i.i:                                ; preds = %98, %130
  %110 = phi i64 [ %136, %130 ], [ %106, %98 ]
  %111 = phi ptr [ %137, %130 ], [ @.str.1, %98 ]
  %112 = load i64, ptr %77, align 8, !tbaa !28
  %113 = icmp eq i64 %110, %112
  %114 = load ptr, ptr %79, align 8, !tbaa !26
  br i1 %113, label %119, label %.thread.i.i.i

.thread.i.i.i:                                    ; preds = %.loopexit10.i.i.i
  %115 = getelementptr inbounds nuw i8, ptr %114, i64 %110
  %116 = load i8, ptr %111, align 1
  store i8 %116, ptr %115, align 1
  %117 = load i64, ptr %78, align 8, !tbaa !27
  %118 = add i64 %117, 1
  store i64 %118, ptr %78, align 8, !tbaa !27
  br label %nqueens_main.exit

119:                                              ; preds = %.loopexit10.i.i.i
  %120 = icmp eq ptr %114, null
  %121 = icmp eq i64 %110, 0
  %122 = or i1 %121, %120
  br i1 %122, label %130, label %123

123:                                              ; preds = %119
  %124 = load i32, ptr %80, align 8, !tbaa !23
  %125 = tail call i64 @"\01_write"(i32 noundef %124, ptr noundef nonnull %114, i64 noundef %110) #13
  store i64 0, ptr %78, align 8, !tbaa !27
  %126 = load i64, ptr %77, align 8, !tbaa !28
  %127 = load ptr, ptr %79, align 8, !tbaa !26
  %128 = icmp ne i64 %126, 0
  %129 = zext i1 %128 to i64
  br label %130

130:                                              ; preds = %123, %119
  %131 = phi ptr [ %127, %123 ], [ %114, %119 ]
  %132 = phi i64 [ 0, %123 ], [ %110, %119 ]
  %133 = phi i64 [ %129, %123 ], [ 0, %119 ]
  %134 = getelementptr inbounds nuw i8, ptr %131, i64 %132
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef align 1 %134, ptr noundef align 1 %111, i64 noundef %133, i1 noundef false) #13
  %135 = load i64, ptr %78, align 8, !tbaa !27
  %136 = add i64 %135, %133
  store i64 %136, ptr %78, align 8, !tbaa !27
  %137 = getelementptr inbounds nuw i8, ptr %111, i64 %133
  %138 = icmp eq i64 %133, 0
  br i1 %138, label %.loopexit10.i.i.i, label %nqueens_main.exit

nqueens_main.exit:                                ; preds = %130, %.thread.i.i.i
  tail call void @free(ptr noundef nonnull %62)
  tail call void @free(ptr noundef nonnull %calloc.i.i)
  %139 = load ptr, ptr @stdout_buffer, align 8, !tbaa !19
  %140 = icmp eq ptr %139, null
  br i1 %140, label %141, label %152

141:                                              ; preds = %nqueens_main.exit
  %142 = tail call dereferenceable_or_null(32) ptr @malloc(i64 noundef 32) #14
  %143 = icmp eq ptr %142, null
  br i1 %143, label %144, label %145

144:                                              ; preds = %141
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

145:                                              ; preds = %141
  store <2 x i64> <i64 8192, i64 0>, ptr %142, align 8, !tbaa !21
  %146 = getelementptr inbounds nuw i8, ptr %142, i64 24
  store i32 1, ptr %146, align 8, !tbaa !23
  %147 = tail call dereferenceable_or_null(8192) ptr @malloc(i64 noundef 8192) #14
  %148 = getelementptr inbounds nuw i8, ptr %142, i64 16
  store ptr %147, ptr %148, align 8, !tbaa !26
  %149 = icmp eq ptr %147, null
  br i1 %149, label %150, label %151

150:                                              ; preds = %145
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

151:                                              ; preds = %145
  store ptr %142, ptr @stdout_buffer, align 8, !tbaa !19
  br label %156

152:                                              ; preds = %nqueens_main.exit
  %153 = getelementptr inbounds nuw i8, ptr %139, i64 16
  %154 = load ptr, ptr %153, align 8, !tbaa !26
  %155 = icmp eq ptr %154, null
  br i1 %155, label %mml_sys_flush.exit, label %156

156:                                              ; preds = %152, %151
  %157 = phi ptr [ %142, %151 ], [ %139, %152 ]
  %158 = phi ptr [ %147, %151 ], [ %154, %152 ]
  %159 = getelementptr inbounds nuw i8, ptr %157, i64 8
  %160 = load i64, ptr %159, align 8, !tbaa !27
  %161 = icmp eq i64 %160, 0
  br i1 %161, label %mml_sys_flush.exit, label %162

162:                                              ; preds = %156
  %163 = getelementptr inbounds nuw i8, ptr %157, i64 24
  %164 = load i32, ptr %163, align 8, !tbaa !23
  %165 = tail call i64 @"\01_write"(i32 noundef %164, ptr noundef nonnull %158, i64 noundef %160) #13
  store i64 0, ptr %159, align 8, !tbaa !27
  br label %mml_sys_flush.exit

mml_sys_flush.exit:                               ; preds = %152, %156, %162
  ret i32 0
}

; Function Attrs: mustprogress nofree nounwind willreturn allockind("alloc,uninitialized") allocsize(0) memory(inaccessiblemem: readwrite, errnomem: write)
declare noalias noundef ptr @malloc(i64 noundef) local_unnamed_addr #3

; Function Attrs: cold noreturn nounwind ssp uwtable(sync)
define internal fastcc void @mml_panic(ptr noundef %0) unnamed_addr #4 {
  %2 = tail call i64 @"\01_write"(i32 noundef 2, ptr noundef nonnull @.str.30, i64 noundef 7) #13
  %3 = tail call i64 @strlen(ptr noundef nonnull dereferenceable(1) %0) #13
  %4 = tail call i64 @"\01_write"(i32 noundef 2, ptr noundef nonnull %0, i64 noundef %3) #13
  %5 = tail call i64 @"\01_write"(i32 noundef 2, ptr noundef nonnull @.str.1, i64 noundef 1) #13
  tail call void @abort() #15
  unreachable
}

declare i64 @"\01_write"(i32 noundef, ptr noundef, i64 noundef) local_unnamed_addr #5

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: read)
declare i64 @strlen(ptr noundef captures(none)) local_unnamed_addr #6

; Function Attrs: cold nofree noreturn nounwind
declare void @abort() local_unnamed_addr #7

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

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.abs.i32(i32, i1 immarg) #11

; Function Attrs: nofree nounwind willreturn allockind("alloc,zeroed") allocsize(0,1) memory(inaccessiblemem: readwrite, errnomem: write)
declare noalias noundef ptr @calloc(i64 noundef, i64 noundef) local_unnamed_addr #12

attributes #0 = { nofree nosync nounwind memory(readwrite, inaccessiblemem: none, target_mem: none) "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #1 = { inlinehint nounwind "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #2 = { nounwind "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #3 = { mustprogress nofree nounwind willreturn allockind("alloc,uninitialized") allocsize(0) memory(inaccessiblemem: readwrite, errnomem: write) "alloc-family"="malloc" "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #4 = { cold noreturn nounwind ssp uwtable(sync) "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #5 = { "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #6 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: read) "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #7 = { cold nofree noreturn nounwind "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #8 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #9 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #10 = { mustprogress nounwind willreturn allockind("free") memory(argmem: readwrite, inaccessiblemem: readwrite) "alloc-family"="malloc" "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #11 = { nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #12 = { nofree nounwind willreturn allockind("alloc,zeroed") allocsize(0,1) memory(inaccessiblemem: readwrite, errnomem: write) "alloc-family"="malloc" }
attributes #13 = { nounwind }
attributes #14 = { allocsize(0) }
attributes #15 = { cold noreturn nounwind }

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
