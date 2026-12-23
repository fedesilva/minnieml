; ModuleID = 'FizzbuzzBuffered_opt.bc'
source_filename = "llvm-link"
target datalayout = "e-m:o-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-n32:64-S128-Fn32"
target triple = "arm64-apple-macosx26.0.0"

%struct.String = type { i32, ptr }

@llvm.global_ctors = appending global [1 x { i32, ptr, ptr }] [{ i32, ptr, ptr } { i32 65535, ptr @_init_global_fizzbuzzbuffered_out, ptr null }]
@str.0 = private constant [8 x i8] c"FizzBuzz", align 1
@str.1 = private constant [4 x i8] c"Fizz", align 1
@str.2 = private constant [4 x i8] c"Buzz", align 1
@fizzbuzzbuffered_out = internal local_unnamed_addr global ptr null
@.str.1 = private unnamed_addr constant [2 x i8] c"\0A\00", align 1
@.str.22 = private unnamed_addr constant [8 x i8] c"panic: \00", align 1
@.str.23 = private unnamed_addr constant [14 x i8] c"out of memory\00", align 1
@stdout_buffer = internal unnamed_addr global ptr null, align 8

; Function Attrs: nounwind
define internal void @_init_global_fizzbuzzbuffered_out() #0 {
entry:
  %0 = tail call dereferenceable_or_null(32) ptr @malloc(i64 noundef 32) #9
  %1 = icmp eq ptr %0, null
  br i1 %1, label %2, label %3

2:                                                ; preds = %entry
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.23)
  unreachable

3:                                                ; preds = %entry
  store <2 x i64> <i64 40960, i64 0>, ptr %0, align 8, !tbaa !10
  %4 = getelementptr inbounds nuw i8, ptr %0, i64 24
  store i32 1, ptr %4, align 8, !tbaa !12
  %5 = tail call dereferenceable_or_null(40960) ptr @malloc(i64 noundef 40960) #9
  %6 = getelementptr inbounds nuw i8, ptr %0, i64 16
  store ptr %5, ptr %6, align 8, !tbaa !16
  %7 = icmp eq ptr %5, null
  br i1 %7, label %8, label %mkBufferWithSize.exit

8:                                                ; preds = %3
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.23)
  unreachable

mkBufferWithSize.exit:                            ; preds = %3
  store ptr %0, ptr @fizzbuzzbuffered_out, align 8
  ret void
}

; Function Attrs: nounwind
define internal void @fizzbuzzbuffered_main() local_unnamed_addr #0 {
entry:
  %0 = alloca [10 x i8], align 1
  %1 = alloca [12 x i8], align 8
  br label %tailrec.then.5.i.i

tailrec.then.5.i.i:                               ; preds = %merge10.i.i, %entry
  %2 = phi i32 [ 1, %entry ], [ %112, %merge10.i.i ]
  %3 = urem i32 %2, 15
  %4 = icmp eq i32 %3, 0
  br i1 %4, label %then8.i.i, label %else9.i.i

then8.i.i:                                        ; preds = %tailrec.then.5.i.i
  %5 = load ptr, ptr @fizzbuzzbuffered_out, align 8, !tbaa !17
  tail call fastcc void @fizzbuzzbuffered_op.writeln.2(ptr %5, %struct.String { i32 8, ptr @str.0 })
  br label %merge10.i.i

else9.i.i:                                        ; preds = %tailrec.then.5.i.i
  %6 = urem i32 %2, 3
  %7 = icmp eq i32 %6, 0
  br i1 %7, label %then17.i.i, label %else18.i.i

then17.i.i:                                       ; preds = %else9.i.i
  %8 = load ptr, ptr @fizzbuzzbuffered_out, align 8, !tbaa !17
  tail call fastcc void @fizzbuzzbuffered_op.writeln.2(ptr %8, %struct.String { i32 4, ptr @str.1 })
  br label %merge10.i.i

else18.i.i:                                       ; preds = %else9.i.i
  %9 = urem i32 %2, 5
  %10 = icmp eq i32 %9, 0
  %11 = load ptr, ptr @fizzbuzzbuffered_out, align 8, !tbaa !17
  br i1 %10, label %then26.i.i, label %else27.i.i

then26.i.i:                                       ; preds = %else18.i.i
  tail call fastcc void @fizzbuzzbuffered_op.writeln.2(ptr %11, %struct.String { i32 4, ptr @str.2 })
  br label %merge10.i.i

else27.i.i:                                       ; preds = %else18.i.i
  %12 = icmp eq ptr %11, null
  br i1 %12, label %merge10.i.i, label %13

13:                                               ; preds = %else27.i.i
  call void @llvm.lifetime.start.p0(ptr nonnull %1) #10
  call void @llvm.lifetime.start.p0(ptr nonnull %0) #10
  br label %14

14:                                               ; preds = %14, %13
  %15 = phi i32 [ %2, %13 ], [ %17, %14 ]
  %16 = phi i64 [ 0, %13 ], [ %22, %14 ]
  %17 = udiv i32 %15, 10
  %18 = mul nuw nsw i32 %17, 246
  %19 = add nuw nsw i32 %18, %15
  %20 = trunc i32 %19 to i8
  %21 = add i8 %20, 48
  %22 = add i64 %16, 1
  %23 = getelementptr inbounds nuw i8, ptr %0, i64 %16
  store i8 %21, ptr %23, align 1, !tbaa !20
  %24 = icmp samesign ult i32 %15, 10
  br i1 %24, label %25, label %14, !llvm.loop !21

25:                                               ; preds = %14
  %26 = getelementptr inbounds nuw i8, ptr %0, i64 %16
  %27 = icmp ugt i64 %22, 11
  br i1 %27, label %38, label %28

28:                                               ; preds = %25
  %29 = icmp eq i64 %22, 0
  br i1 %29, label %.loopexit2.i.thread.i.i, label %30

.loopexit2.i.thread.i.i:                          ; preds = %28
  call void @llvm.lifetime.end.p0(ptr nonnull %0) #10
  br label %.loopexit.i.i.i

30:                                               ; preds = %28
  %31 = icmp samesign ult i64 %22, 8
  br i1 %31, label %.preheader, label %32

.preheader:                                       ; preds = %32, %30
  %.ph = phi i64 [ %36, %32 ], [ %22, %30 ]
  %.ph51 = phi i64 [ 8, %32 ], [ 0, %30 ]
  br label %39

32:                                               ; preds = %30
  %33 = getelementptr inbounds i8, ptr %26, i64 -7
  %34 = load <8 x i8>, ptr %33, align 1, !tbaa !20
  %35 = shufflevector <8 x i8> %34, <8 x i8> poison, <8 x i32> <i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  store <8 x i8> %35, ptr %1, align 8, !tbaa !20
  %36 = and i64 %22, 7
  %37 = icmp eq i64 %22, 8
  br i1 %37, label %.thread.i.i.i, label %.preheader

38:                                               ; preds = %25
  call void @llvm.lifetime.end.p0(ptr nonnull %0) #10
  br label %.loopexit.i.i.i

39:                                               ; preds = %.preheader, %39
  %40 = phi i64 [ %42, %39 ], [ %.ph, %.preheader ]
  %41 = phi i64 [ %45, %39 ], [ %.ph51, %.preheader ]
  %42 = add i64 %40, -1
  %43 = getelementptr inbounds nuw i8, ptr %0, i64 %42
  %44 = load i8, ptr %43, align 1, !tbaa !20
  %45 = add i64 %41, 1
  %46 = getelementptr inbounds nuw i8, ptr %1, i64 %41
  store i8 %44, ptr %46, align 1, !tbaa !20
  %47 = icmp eq i64 %42, 0
  br i1 %47, label %.loopexit2.i.i.i, label %39, !llvm.loop !23

.thread.i.i.i:                                    ; preds = %32
  call void @llvm.lifetime.end.p0(ptr nonnull %0) #10
  br label %49

.loopexit2.i.i.i:                                 ; preds = %39
  call void @llvm.lifetime.end.p0(ptr nonnull %0) #10
  %48 = icmp eq i64 %45, 0
  br i1 %48, label %.loopexit.i.i.i, label %49

49:                                               ; preds = %.loopexit2.i.i.i, %.thread.i.i.i
  %50 = phi i64 [ 8, %.thread.i.i.i ], [ %45, %.loopexit2.i.i.i ]
  %51 = getelementptr inbounds nuw i8, ptr %11, i64 8
  %52 = getelementptr inbounds nuw i8, ptr %11, i64 16
  %53 = getelementptr inbounds nuw i8, ptr %11, i64 24
  %54 = load i64, ptr %51, align 8, !tbaa !26
  br label %55

55:                                               ; preds = %71, %49
  %56 = phi i64 [ %79, %71 ], [ %54, %49 ]
  %57 = phi i64 [ %81, %71 ], [ %50, %49 ]
  %58 = phi ptr [ %80, %71 ], [ %1, %49 ]
  %59 = load i64, ptr %11, align 8, !tbaa !27
  %60 = icmp eq i64 %56, %59
  %61 = load ptr, ptr %52, align 8, !tbaa !16
  br i1 %60, label %62, label %71

62:                                               ; preds = %55
  %63 = icmp eq ptr %61, null
  %64 = icmp eq i64 %56, 0
  %65 = or i1 %64, %63
  br i1 %65, label %71, label %66

66:                                               ; preds = %62
  %67 = load i32, ptr %53, align 8, !tbaa !12
  %68 = tail call i64 @"\01_write"(i32 noundef %67, ptr noundef nonnull %61, i64 noundef %56) #10
  store i64 0, ptr %51, align 8, !tbaa !26
  %69 = load i64, ptr %11, align 8, !tbaa !27
  %70 = load ptr, ptr %52, align 8, !tbaa !16
  br label %71

71:                                               ; preds = %66, %62, %55
  %72 = phi ptr [ %70, %66 ], [ %61, %62 ], [ %61, %55 ]
  %73 = phi i64 [ 0, %66 ], [ %56, %62 ], [ %56, %55 ]
  %74 = phi i64 [ %69, %66 ], [ %56, %62 ], [ %59, %55 ]
  %75 = sub i64 %74, %73
  %76 = tail call i64 @llvm.umin.i64(i64 %57, i64 %75)
  %77 = getelementptr inbounds nuw i8, ptr %72, i64 %73
  call void @llvm.memcpy.p0.p0.i64(ptr noundef align 1 %77, ptr noundef align 1 %58, i64 noundef %76, i1 noundef false) #10
  %78 = load i64, ptr %51, align 8, !tbaa !26
  %79 = add i64 %78, %76
  store i64 %79, ptr %51, align 8, !tbaa !26
  %80 = getelementptr inbounds nuw i8, ptr %58, i64 %76
  %81 = sub i64 %57, %76
  %82 = icmp eq i64 %81, 0
  br i1 %82, label %.preheader.i.i.i, label %55

.preheader.i.i.i:                                 ; preds = %71, %103
  %83 = phi i64 [ %109, %103 ], [ %79, %71 ]
  %84 = phi ptr [ %110, %103 ], [ @.str.1, %71 ]
  %85 = load i64, ptr %11, align 8, !tbaa !27
  %86 = icmp eq i64 %83, %85
  %87 = load ptr, ptr %52, align 8, !tbaa !16
  br i1 %86, label %92, label %.thread1.i.i.i

.thread1.i.i.i:                                   ; preds = %.preheader.i.i.i
  %88 = getelementptr inbounds nuw i8, ptr %87, i64 %83
  %89 = load i8, ptr %84, align 1
  store i8 %89, ptr %88, align 1
  %90 = load i64, ptr %51, align 8, !tbaa !26
  %91 = add i64 %90, 1
  store i64 %91, ptr %51, align 8, !tbaa !26
  br label %.loopexit.i.i.i

92:                                               ; preds = %.preheader.i.i.i
  %93 = icmp eq ptr %87, null
  %94 = icmp eq i64 %83, 0
  %95 = or i1 %94, %93
  br i1 %95, label %103, label %96

96:                                               ; preds = %92
  %97 = load i32, ptr %53, align 8, !tbaa !12
  %98 = tail call i64 @"\01_write"(i32 noundef %97, ptr noundef nonnull %87, i64 noundef %83) #10
  store i64 0, ptr %51, align 8, !tbaa !26
  %99 = load i64, ptr %11, align 8, !tbaa !27
  %100 = load ptr, ptr %52, align 8, !tbaa !16
  %101 = icmp ne i64 %99, 0
  %102 = zext i1 %101 to i64
  br label %103

103:                                              ; preds = %96, %92
  %104 = phi ptr [ %100, %96 ], [ %87, %92 ]
  %105 = phi i64 [ 0, %96 ], [ %83, %92 ]
  %106 = phi i64 [ %102, %96 ], [ 0, %92 ]
  %107 = getelementptr inbounds nuw i8, ptr %104, i64 %105
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef align 1 %107, ptr noundef align 1 %84, i64 noundef %106, i1 noundef false) #10
  %108 = load i64, ptr %51, align 8, !tbaa !26
  %109 = add i64 %108, %106
  store i64 %109, ptr %51, align 8, !tbaa !26
  %110 = getelementptr inbounds nuw i8, ptr %84, i64 %106
  %111 = icmp eq i64 %106, 0
  br i1 %111, label %.preheader.i.i.i, label %.loopexit.i.i.i

.loopexit.i.i.i:                                  ; preds = %103, %.thread1.i.i.i, %.loopexit2.i.i.i, %38, %.loopexit2.i.thread.i.i
  call void @llvm.lifetime.end.p0(ptr nonnull %1) #10
  br label %merge10.i.i

merge10.i.i:                                      ; preds = %.loopexit.i.i.i, %else27.i.i, %then26.i.i, %then17.i.i, %then8.i.i
  %112 = add nuw nsw i32 %2, 1
  %exitcond.not.i.i = icmp eq i32 %112, 10000001
  br i1 %exitcond.not.i.i, label %fizzbuzzbuffered_fizzbuzz.exit, label %tailrec.then.5.i.i

fizzbuzzbuffered_fizzbuzz.exit:                   ; preds = %merge10.i.i
  %113 = load ptr, ptr @fizzbuzzbuffered_out, align 8, !tbaa !17
  %114 = icmp eq ptr %113, null
  br i1 %114, label %flush.exit, label %115

115:                                              ; preds = %fizzbuzzbuffered_fizzbuzz.exit
  %116 = getelementptr inbounds nuw i8, ptr %113, i64 16
  %117 = load ptr, ptr %116, align 8, !tbaa !16
  %118 = icmp eq ptr %117, null
  br i1 %118, label %flush.exit, label %119

119:                                              ; preds = %115
  %120 = getelementptr inbounds nuw i8, ptr %113, i64 8
  %121 = load i64, ptr %120, align 8, !tbaa !26
  %122 = icmp eq i64 %121, 0
  br i1 %122, label %flush.exit, label %123

123:                                              ; preds = %119
  %124 = getelementptr inbounds nuw i8, ptr %113, i64 24
  %125 = load i32, ptr %124, align 8, !tbaa !12
  %126 = tail call i64 @"\01_write"(i32 noundef %125, ptr noundef nonnull %117, i64 noundef %121) #10
  store i64 0, ptr %120, align 8, !tbaa !26
  br label %flush.exit

flush.exit:                                       ; preds = %fizzbuzzbuffered_fizzbuzz.exit, %115, %119, %123
  ret void
}

; Function Attrs: nounwind
define internal fastcc void @fizzbuzzbuffered_op.writeln.2(ptr nofree captures(address_is_null) %0, %struct.String %1) unnamed_addr #0 {
entry:
  %.fca.0.extract.i = extractvalue %struct.String %1, 0
  %.fca.1.extract.i = extractvalue %struct.String %1, 1
  %2 = icmp ne ptr %0, null
  %3 = icmp ne ptr %.fca.1.extract.i, null
  %4 = icmp ne i32 %.fca.0.extract.i, 0
  %5 = and i1 %3, %4
  %6 = and i1 %2, %5
  br i1 %6, label %7, label %40

7:                                                ; preds = %entry
  %.sroa.0.0.insert.ext.i = zext nneg i32 %.fca.0.extract.i to i64
  %8 = getelementptr inbounds nuw i8, ptr %0, i64 8
  %9 = getelementptr inbounds nuw i8, ptr %0, i64 16
  %10 = getelementptr inbounds nuw i8, ptr %0, i64 24
  %11 = load i64, ptr %8, align 8, !tbaa !26
  br label %12

12:                                               ; preds = %28, %7
  %13 = phi i64 [ %36, %28 ], [ %11, %7 ]
  %14 = phi i64 [ %38, %28 ], [ %.sroa.0.0.insert.ext.i, %7 ]
  %15 = phi ptr [ %37, %28 ], [ %.fca.1.extract.i, %7 ]
  %16 = load i64, ptr %0, align 8, !tbaa !27
  %17 = icmp eq i64 %13, %16
  %18 = load ptr, ptr %9, align 8, !tbaa !16
  br i1 %17, label %19, label %28

19:                                               ; preds = %12
  %20 = icmp eq ptr %18, null
  %21 = icmp eq i64 %13, 0
  %22 = or i1 %21, %20
  br i1 %22, label %28, label %23

23:                                               ; preds = %19
  %24 = load i32, ptr %10, align 8, !tbaa !12
  %25 = tail call i64 @"\01_write"(i32 noundef %24, ptr noundef nonnull %18, i64 noundef %13) #10
  store i64 0, ptr %8, align 8, !tbaa !26
  %26 = load i64, ptr %0, align 8, !tbaa !27
  %27 = load ptr, ptr %9, align 8, !tbaa !16
  br label %28

28:                                               ; preds = %23, %19, %12
  %29 = phi ptr [ %27, %23 ], [ %18, %19 ], [ %18, %12 ]
  %30 = phi i64 [ 0, %23 ], [ %13, %19 ], [ %13, %12 ]
  %31 = phi i64 [ %26, %23 ], [ %13, %19 ], [ %16, %12 ]
  %32 = sub i64 %31, %30
  %33 = tail call i64 @llvm.umin.i64(i64 %14, i64 %32)
  %34 = getelementptr inbounds nuw i8, ptr %29, i64 %30
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef align 1 %34, ptr noundef align 1 %15, i64 noundef %33, i1 noundef false) #10
  %35 = load i64, ptr %8, align 8, !tbaa !26
  %36 = add i64 %35, %33
  store i64 %36, ptr %8, align 8, !tbaa !26
  %37 = getelementptr inbounds nuw i8, ptr %15, i64 %33
  %38 = sub i64 %14, %33
  %39 = icmp eq i64 %38, 0
  br i1 %39, label %.loopexit.i, label %12

40:                                               ; preds = %entry
  br i1 %2, label %..loopexit_crit_edge.i, label %fizzbuzzbuffered__anon_133.exit

..loopexit_crit_edge.i:                           ; preds = %40
  %.phi.trans.insert.i = getelementptr inbounds nuw i8, ptr %0, i64 8
  %.pre.i = load i64, ptr %.phi.trans.insert.i, align 8, !tbaa !26
  br label %.loopexit.i

.loopexit.i:                                      ; preds = %28, %..loopexit_crit_edge.i
  %41 = phi i64 [ %.pre.i, %..loopexit_crit_edge.i ], [ %36, %28 ]
  %42 = getelementptr inbounds nuw i8, ptr %0, i64 8
  %43 = getelementptr inbounds nuw i8, ptr %0, i64 16
  %44 = getelementptr inbounds nuw i8, ptr %0, i64 24
  br label %45

45:                                               ; preds = %66, %.loopexit.i
  %46 = phi i64 [ %72, %66 ], [ %41, %.loopexit.i ]
  %47 = phi ptr [ %73, %66 ], [ @.str.1, %.loopexit.i ]
  %48 = load i64, ptr %0, align 8, !tbaa !27
  %49 = icmp eq i64 %46, %48
  %50 = load ptr, ptr %43, align 8, !tbaa !16
  br i1 %49, label %55, label %.thread.i

.thread.i:                                        ; preds = %45
  %51 = getelementptr inbounds nuw i8, ptr %50, i64 %46
  %52 = load i8, ptr %47, align 1
  store i8 %52, ptr %51, align 1
  %53 = load i64, ptr %42, align 8, !tbaa !26
  %54 = add i64 %53, 1
  store i64 %54, ptr %42, align 8, !tbaa !26
  br label %fizzbuzzbuffered__anon_133.exit

55:                                               ; preds = %45
  %56 = icmp eq ptr %50, null
  %57 = icmp eq i64 %46, 0
  %58 = or i1 %57, %56
  br i1 %58, label %66, label %59

59:                                               ; preds = %55
  %60 = load i32, ptr %44, align 8, !tbaa !12
  %61 = tail call i64 @"\01_write"(i32 noundef %60, ptr noundef nonnull %50, i64 noundef %46) #10
  store i64 0, ptr %42, align 8, !tbaa !26
  %62 = load i64, ptr %0, align 8, !tbaa !27
  %63 = load ptr, ptr %43, align 8, !tbaa !16
  %64 = icmp ne i64 %62, 0
  %65 = zext i1 %64 to i64
  br label %66

66:                                               ; preds = %59, %55
  %67 = phi ptr [ %63, %59 ], [ %50, %55 ]
  %68 = phi i64 [ 0, %59 ], [ %46, %55 ]
  %69 = phi i64 [ %65, %59 ], [ 0, %55 ]
  %70 = getelementptr inbounds nuw i8, ptr %67, i64 %68
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef align 1 %70, ptr noundef align 1 %47, i64 noundef %69, i1 noundef false) #10
  %71 = load i64, ptr %42, align 8, !tbaa !26
  %72 = add i64 %71, %69
  store i64 %72, ptr %42, align 8, !tbaa !26
  %73 = getelementptr inbounds nuw i8, ptr %47, i64 %69
  %74 = icmp eq i64 %69, 0
  br i1 %74, label %45, label %fizzbuzzbuffered__anon_133.exit

fizzbuzzbuffered__anon_133.exit:                  ; preds = %66, %40, %.thread.i
  ret void
}

; Function Attrs: nounwind
define noundef i32 @main(i32 %0, ptr nofree readnone captures(none) %1) local_unnamed_addr #0 {
entry:
  tail call void @fizzbuzzbuffered_main()
  tail call void @mml_sys_flush()
  ret i32 0
}

; Function Attrs: mustprogress nofree nounwind willreturn allockind("alloc,uninitialized") allocsize(0) memory(inaccessiblemem: readwrite, errnomem: write)
declare noalias noundef ptr @malloc(i64 noundef) local_unnamed_addr #1

; Function Attrs: cold noreturn nounwind ssp uwtable(sync)
define internal fastcc void @mml_panic(ptr noundef %0) unnamed_addr #2 {
  %2 = tail call i64 @"\01_write"(i32 noundef 2, ptr noundef nonnull @.str.22, i64 noundef 7) #10
  %3 = tail call i64 @strlen(ptr noundef nonnull dereferenceable(1) %0) #10
  %4 = tail call i64 @"\01_write"(i32 noundef 2, ptr noundef nonnull %0, i64 noundef %3) #10
  %5 = tail call i64 @"\01_write"(i32 noundef 2, ptr noundef nonnull @.str.1, i64 noundef 1) #10
  tail call void @abort() #11
  unreachable
}

declare i64 @"\01_write"(i32 noundef, ptr noundef, i64 noundef) local_unnamed_addr #3

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: read)
declare i64 @strlen(ptr noundef captures(none)) local_unnamed_addr #4

; Function Attrs: cold nofree noreturn nounwind
declare void @abort() local_unnamed_addr #5

; Function Attrs: nounwind ssp uwtable(sync)
define internal void @mml_sys_flush() local_unnamed_addr #6 {
  %1 = load ptr, ptr @stdout_buffer, align 8, !tbaa !28
  %2 = icmp eq ptr %1, null
  br i1 %2, label %3, label %14

3:                                                ; preds = %0
  %4 = tail call dereferenceable_or_null(32) ptr @malloc(i64 noundef 32) #9
  %5 = icmp eq ptr %4, null
  br i1 %5, label %6, label %7

6:                                                ; preds = %3
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.23)
  unreachable

7:                                                ; preds = %3
  store <2 x i64> <i64 8192, i64 0>, ptr %4, align 8, !tbaa !10
  %8 = getelementptr inbounds nuw i8, ptr %4, i64 24
  store i32 1, ptr %8, align 8, !tbaa !12
  %9 = tail call dereferenceable_or_null(8192) ptr @malloc(i64 noundef 8192) #9
  %10 = getelementptr inbounds nuw i8, ptr %4, i64 16
  store ptr %9, ptr %10, align 8, !tbaa !16
  %11 = icmp eq ptr %9, null
  br i1 %11, label %12, label %13

12:                                               ; preds = %7
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.23)
  unreachable

13:                                               ; preds = %7
  store ptr %4, ptr @stdout_buffer, align 8, !tbaa !28
  br label %18

14:                                               ; preds = %0
  %15 = getelementptr inbounds nuw i8, ptr %1, i64 16
  %16 = load ptr, ptr %15, align 8, !tbaa !16
  %17 = icmp eq ptr %16, null
  br i1 %17, label %28, label %18

18:                                               ; preds = %13, %14
  %19 = phi ptr [ %4, %13 ], [ %1, %14 ]
  %20 = phi ptr [ %9, %13 ], [ %16, %14 ]
  %21 = getelementptr inbounds nuw i8, ptr %19, i64 8
  %22 = load i64, ptr %21, align 8, !tbaa !26
  %23 = icmp eq i64 %22, 0
  br i1 %23, label %28, label %24

24:                                               ; preds = %18
  %25 = getelementptr inbounds nuw i8, ptr %19, i64 24
  %26 = load i32, ptr %25, align 8, !tbaa !12
  %27 = tail call i64 @"\01_write"(i32 noundef %26, ptr noundef nonnull %20, i64 noundef %22) #10
  store i64 0, ptr %21, align 8, !tbaa !26
  br label %28

28:                                               ; preds = %24, %18, %14
  ret void
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.umin.i64(i64, i64) #7

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #8

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #8

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #8

attributes #0 = { nounwind "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #1 = { mustprogress nofree nounwind willreturn allockind("alloc,uninitialized") allocsize(0) memory(inaccessiblemem: readwrite, errnomem: write) "alloc-family"="malloc" "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #2 = { cold noreturn nounwind ssp uwtable(sync) "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #3 = { "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #4 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: read) "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #5 = { cold nofree noreturn nounwind "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #6 = { nounwind ssp uwtable(sync) "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #7 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #8 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #9 = { allocsize(0) }
attributes #10 = { nounwind }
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
!10 = !{!11, !11, i64 0}
!11 = !{!"long", !4, i64 0}
!12 = !{!13, !3, i64 24}
!13 = !{!"", !11, i64 0, !11, i64 8, !14, i64 16, !3, i64 24}
!14 = !{!"p1 omnipotent char", !15, i64 0}
!15 = !{!"any pointer", !4, i64 0}
!16 = !{!13, !14, i64 16}
!17 = !{!18, !18, i64 0}
!18 = !{!"Buffer", !19, i64 0}
!19 = !{!"MML TBAA Root"}
!20 = !{!4, !4, i64 0}
!21 = distinct !{!21, !22}
!22 = !{!"llvm.loop.mustprogress"}
!23 = distinct !{!23, !22, !24, !25}
!24 = !{!"llvm.loop.unroll.runtime.disable"}
!25 = !{!"llvm.loop.isvectorized", i32 1}
!26 = !{!13, !11, i64 8}
!27 = !{!13, !11, i64 0}
!28 = !{!15, !15, i64 0}
