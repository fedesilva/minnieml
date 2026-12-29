; ModuleID = 'FizzbuzzBuffered_opt.bc'
source_filename = "llvm-link"
target datalayout = "e-m:o-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-n32:64-S128-Fn32"
target triple = "arm64-apple-macosx26.0.0"

%struct.String = type { i32, ptr }

@llvm.global_ctors = appending global [1 x { i32, ptr, ptr }] [{ i32, ptr, ptr } { i32 65535, ptr @_init_globals, ptr null }]
@str.0 = private constant [8 x i8] c"FizzBuzz", align 1
@str.1 = private constant [4 x i8] c"Fizz", align 1
@str.2 = private constant [4 x i8] c"Buzz", align 1
@fizzbuzzbuffered_out = internal unnamed_addr global ptr null
@.str.1 = private unnamed_addr constant [2 x i8] c"\0A\00", align 1
@.str.30 = private unnamed_addr constant [8 x i8] c"panic: \00", align 1
@.str.31 = private unnamed_addr constant [14 x i8] c"out of memory\00", align 1
@stdout_buffer = internal unnamed_addr global ptr null, align 8

; Function Attrs: nounwind
define internal void @_init_globals() #0 {
  %1 = tail call dereferenceable_or_null(32) ptr @malloc(i64 noundef 32) #7
  %2 = icmp eq ptr %1, null
  br i1 %2, label %3, label %4

3:                                                ; preds = %0
  tail call fastcc void @mml_panic()
  unreachable

4:                                                ; preds = %0
  store <2 x i64> <i64 40960, i64 0>, ptr %1, align 8, !tbaa !10
  %5 = getelementptr inbounds nuw i8, ptr %1, i64 24
  store i32 1, ptr %5, align 8, !tbaa !12
  %6 = tail call dereferenceable_or_null(40960) ptr @malloc(i64 noundef 40960) #7
  %7 = getelementptr inbounds nuw i8, ptr %1, i64 16
  store ptr %6, ptr %7, align 8, !tbaa !16
  %8 = icmp eq ptr %6, null
  br i1 %8, label %9, label %_init_global_fizzbuzzbuffered_out.exit

9:                                                ; preds = %4
  tail call fastcc void @mml_panic()
  unreachable

_init_global_fizzbuzzbuffered_out.exit:           ; preds = %4
  store ptr %1, ptr @fizzbuzzbuffered_out, align 8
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
  %11 = load i64, ptr %8, align 8, !tbaa !17
  br label %12

12:                                               ; preds = %28, %7
  %13 = phi i64 [ %36, %28 ], [ %11, %7 ]
  %14 = phi i64 [ %38, %28 ], [ %.sroa.0.0.insert.ext.i, %7 ]
  %15 = phi ptr [ %37, %28 ], [ %.fca.1.extract.i, %7 ]
  %16 = load i64, ptr %0, align 8, !tbaa !18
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
  %25 = tail call i64 @"\01_write"(i32 noundef %24, ptr noundef nonnull %18, i64 noundef %13) #8
  store i64 0, ptr %8, align 8, !tbaa !17
  %26 = load i64, ptr %0, align 8, !tbaa !18
  %27 = load ptr, ptr %9, align 8, !tbaa !16
  br label %28

28:                                               ; preds = %23, %19, %12
  %29 = phi ptr [ %27, %23 ], [ %18, %19 ], [ %18, %12 ]
  %30 = phi i64 [ 0, %23 ], [ %13, %19 ], [ %13, %12 ]
  %31 = phi i64 [ %26, %23 ], [ %13, %19 ], [ %16, %12 ]
  %32 = sub i64 %31, %30
  %33 = tail call i64 @llvm.umin.i64(i64 %14, i64 %32)
  %34 = getelementptr inbounds nuw i8, ptr %29, i64 %30
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef align 1 %34, ptr noundef align 1 %15, i64 noundef %33, i1 noundef false) #8
  %35 = load i64, ptr %8, align 8, !tbaa !17
  %36 = add i64 %35, %33
  store i64 %36, ptr %8, align 8, !tbaa !17
  %37 = getelementptr inbounds nuw i8, ptr %15, i64 %33
  %38 = sub i64 %14, %33
  %39 = icmp eq i64 %38, 0
  br i1 %39, label %.loopexit.i, label %12

40:                                               ; preds = %entry
  br i1 %2, label %..loopexit_crit_edge.i, label %fizzbuzzbuffered__anon_123.exit

..loopexit_crit_edge.i:                           ; preds = %40
  %.phi.trans.insert.i = getelementptr inbounds nuw i8, ptr %0, i64 8
  %.pre.i = load i64, ptr %.phi.trans.insert.i, align 8, !tbaa !17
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
  %48 = load i64, ptr %0, align 8, !tbaa !18
  %49 = icmp eq i64 %46, %48
  %50 = load ptr, ptr %43, align 8, !tbaa !16
  br i1 %49, label %55, label %.thread.i

.thread.i:                                        ; preds = %45
  %51 = getelementptr inbounds nuw i8, ptr %50, i64 %46
  %52 = load i8, ptr %47, align 1
  store i8 %52, ptr %51, align 1
  %53 = load i64, ptr %42, align 8, !tbaa !17
  %54 = add i64 %53, 1
  store i64 %54, ptr %42, align 8, !tbaa !17
  br label %fizzbuzzbuffered__anon_123.exit

55:                                               ; preds = %45
  %56 = icmp eq ptr %50, null
  %57 = icmp eq i64 %46, 0
  %58 = or i1 %57, %56
  br i1 %58, label %66, label %59

59:                                               ; preds = %55
  %60 = load i32, ptr %44, align 8, !tbaa !12
  %61 = tail call i64 @"\01_write"(i32 noundef %60, ptr noundef nonnull %50, i64 noundef %46) #8
  store i64 0, ptr %42, align 8, !tbaa !17
  %62 = load i64, ptr %0, align 8, !tbaa !18
  %63 = load ptr, ptr %43, align 8, !tbaa !16
  %64 = icmp ne i64 %62, 0
  %65 = zext i1 %64 to i64
  br label %66

66:                                               ; preds = %59, %55
  %67 = phi ptr [ %63, %59 ], [ %50, %55 ]
  %68 = phi i64 [ 0, %59 ], [ %46, %55 ]
  %69 = phi i64 [ %65, %59 ], [ 0, %55 ]
  %70 = getelementptr inbounds nuw i8, ptr %67, i64 %68
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef align 1 %70, ptr noundef align 1 %47, i64 noundef %69, i1 noundef false) #8
  %71 = load i64, ptr %42, align 8, !tbaa !17
  %72 = add i64 %71, %69
  store i64 %72, ptr %42, align 8, !tbaa !17
  %73 = getelementptr inbounds nuw i8, ptr %47, i64 %69
  %74 = icmp eq i64 %69, 0
  br i1 %74, label %45, label %fizzbuzzbuffered__anon_123.exit

fizzbuzzbuffered__anon_123.exit:                  ; preds = %66, %40, %.thread.i
  ret void
}

; Function Attrs: nounwind
define noundef i32 @main(i32 %0, ptr nofree readnone captures(none) %1) local_unnamed_addr #0 {
entry:
  %2 = alloca [10 x i8], align 1
  %3 = alloca [12 x i8], align 8
  br label %tailrec.then.5.i.i.i

tailrec.then.5.i.i.i:                             ; preds = %merge10.i.i.i, %entry
  %4 = phi i32 [ 1, %entry ], [ %114, %merge10.i.i.i ]
  %5 = urem i32 %4, 15
  %6 = icmp eq i32 %5, 0
  br i1 %6, label %then8.i.i.i, label %else9.i.i.i

then8.i.i.i:                                      ; preds = %tailrec.then.5.i.i.i
  %7 = load ptr, ptr @fizzbuzzbuffered_out, align 8, !tbaa !19
  tail call fastcc void @fizzbuzzbuffered_op.writeln.2(ptr %7, %struct.String { i32 8, ptr @str.0 })
  br label %merge10.i.i.i

else9.i.i.i:                                      ; preds = %tailrec.then.5.i.i.i
  %8 = urem i32 %4, 3
  %9 = icmp eq i32 %8, 0
  br i1 %9, label %then17.i.i.i, label %else18.i.i.i

then17.i.i.i:                                     ; preds = %else9.i.i.i
  %10 = load ptr, ptr @fizzbuzzbuffered_out, align 8, !tbaa !19
  tail call fastcc void @fizzbuzzbuffered_op.writeln.2(ptr %10, %struct.String { i32 4, ptr @str.1 })
  br label %merge10.i.i.i

else18.i.i.i:                                     ; preds = %else9.i.i.i
  %11 = urem i32 %4, 5
  %12 = icmp eq i32 %11, 0
  %13 = load ptr, ptr @fizzbuzzbuffered_out, align 8, !tbaa !19
  br i1 %12, label %then26.i.i.i, label %else27.i.i.i

then26.i.i.i:                                     ; preds = %else18.i.i.i
  tail call fastcc void @fizzbuzzbuffered_op.writeln.2(ptr %13, %struct.String { i32 4, ptr @str.2 })
  br label %merge10.i.i.i

else27.i.i.i:                                     ; preds = %else18.i.i.i
  %14 = icmp eq ptr %13, null
  br i1 %14, label %merge10.i.i.i, label %15

15:                                               ; preds = %else27.i.i.i
  call void @llvm.lifetime.start.p0(ptr nonnull %3) #8
  call void @llvm.lifetime.start.p0(ptr nonnull %2) #8
  br label %16

16:                                               ; preds = %16, %15
  %17 = phi i32 [ %4, %15 ], [ %19, %16 ]
  %18 = phi i64 [ 0, %15 ], [ %24, %16 ]
  %19 = udiv i32 %17, 10
  %20 = mul nuw nsw i32 %19, 246
  %21 = add nuw nsw i32 %20, %17
  %22 = trunc i32 %21 to i8
  %23 = add i8 %22, 48
  %24 = add i64 %18, 1
  %25 = getelementptr inbounds nuw i8, ptr %2, i64 %18
  store i8 %23, ptr %25, align 1, !tbaa !22
  %26 = icmp samesign ult i32 %17, 10
  br i1 %26, label %27, label %16, !llvm.loop !23

27:                                               ; preds = %16
  %28 = getelementptr inbounds nuw i8, ptr %2, i64 %18
  %29 = icmp ugt i64 %24, 11
  br i1 %29, label %40, label %30

30:                                               ; preds = %27
  %31 = icmp eq i64 %24, 0
  br i1 %31, label %.loopexit2.i.thread.i.i.i, label %32

.loopexit2.i.thread.i.i.i:                        ; preds = %30
  call void @llvm.lifetime.end.p0(ptr nonnull %2) #8
  br label %.loopexit.i.i.i.i

32:                                               ; preds = %30
  %33 = icmp samesign ult i64 %24, 8
  br i1 %33, label %.preheader, label %34

.preheader:                                       ; preds = %34, %32
  %.ph = phi i64 [ %38, %34 ], [ %24, %32 ]
  %.ph56 = phi i64 [ 8, %34 ], [ 0, %32 ]
  br label %41

34:                                               ; preds = %32
  %35 = getelementptr inbounds i8, ptr %28, i64 -7
  %36 = load <8 x i8>, ptr %35, align 1, !tbaa !22
  %37 = shufflevector <8 x i8> %36, <8 x i8> poison, <8 x i32> <i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  store <8 x i8> %37, ptr %3, align 8, !tbaa !22
  %38 = and i64 %24, 7
  %39 = icmp eq i64 %24, 8
  br i1 %39, label %.thread.i.i.i.i, label %.preheader

40:                                               ; preds = %27
  call void @llvm.lifetime.end.p0(ptr nonnull %2) #8
  br label %.loopexit.i.i.i.i

41:                                               ; preds = %.preheader, %41
  %42 = phi i64 [ %44, %41 ], [ %.ph, %.preheader ]
  %43 = phi i64 [ %47, %41 ], [ %.ph56, %.preheader ]
  %44 = add i64 %42, -1
  %45 = getelementptr inbounds nuw i8, ptr %2, i64 %44
  %46 = load i8, ptr %45, align 1, !tbaa !22
  %47 = add i64 %43, 1
  %48 = getelementptr inbounds nuw i8, ptr %3, i64 %43
  store i8 %46, ptr %48, align 1, !tbaa !22
  %49 = icmp eq i64 %44, 0
  br i1 %49, label %.loopexit2.i.i.i.i, label %41, !llvm.loop !25

.thread.i.i.i.i:                                  ; preds = %34
  call void @llvm.lifetime.end.p0(ptr nonnull %2) #8
  br label %51

.loopexit2.i.i.i.i:                               ; preds = %41
  call void @llvm.lifetime.end.p0(ptr nonnull %2) #8
  %50 = icmp eq i64 %47, 0
  br i1 %50, label %.loopexit.i.i.i.i, label %51

51:                                               ; preds = %.loopexit2.i.i.i.i, %.thread.i.i.i.i
  %52 = phi i64 [ 8, %.thread.i.i.i.i ], [ %47, %.loopexit2.i.i.i.i ]
  %53 = getelementptr inbounds nuw i8, ptr %13, i64 8
  %54 = getelementptr inbounds nuw i8, ptr %13, i64 16
  %55 = getelementptr inbounds nuw i8, ptr %13, i64 24
  %56 = load i64, ptr %53, align 8, !tbaa !17
  br label %57

57:                                               ; preds = %73, %51
  %58 = phi i64 [ %81, %73 ], [ %56, %51 ]
  %59 = phi i64 [ %83, %73 ], [ %52, %51 ]
  %60 = phi ptr [ %82, %73 ], [ %3, %51 ]
  %61 = load i64, ptr %13, align 8, !tbaa !18
  %62 = icmp eq i64 %58, %61
  %63 = load ptr, ptr %54, align 8, !tbaa !16
  br i1 %62, label %64, label %73

64:                                               ; preds = %57
  %65 = icmp eq ptr %63, null
  %66 = icmp eq i64 %58, 0
  %67 = or i1 %66, %65
  br i1 %67, label %73, label %68

68:                                               ; preds = %64
  %69 = load i32, ptr %55, align 8, !tbaa !12
  %70 = tail call i64 @"\01_write"(i32 noundef %69, ptr noundef nonnull %63, i64 noundef %58) #8
  store i64 0, ptr %53, align 8, !tbaa !17
  %71 = load i64, ptr %13, align 8, !tbaa !18
  %72 = load ptr, ptr %54, align 8, !tbaa !16
  br label %73

73:                                               ; preds = %68, %64, %57
  %74 = phi ptr [ %72, %68 ], [ %63, %64 ], [ %63, %57 ]
  %75 = phi i64 [ 0, %68 ], [ %58, %64 ], [ %58, %57 ]
  %76 = phi i64 [ %71, %68 ], [ %58, %64 ], [ %61, %57 ]
  %77 = sub i64 %76, %75
  %78 = tail call i64 @llvm.umin.i64(i64 %59, i64 %77)
  %79 = getelementptr inbounds nuw i8, ptr %74, i64 %75
  call void @llvm.memcpy.p0.p0.i64(ptr noundef align 1 %79, ptr noundef align 1 %60, i64 noundef %78, i1 noundef false) #8
  %80 = load i64, ptr %53, align 8, !tbaa !17
  %81 = add i64 %80, %78
  store i64 %81, ptr %53, align 8, !tbaa !17
  %82 = getelementptr inbounds nuw i8, ptr %60, i64 %78
  %83 = sub i64 %59, %78
  %84 = icmp eq i64 %83, 0
  br i1 %84, label %.preheader.i.i.i.i, label %57

.preheader.i.i.i.i:                               ; preds = %73, %105
  %85 = phi i64 [ %111, %105 ], [ %81, %73 ]
  %86 = phi ptr [ %112, %105 ], [ @.str.1, %73 ]
  %87 = load i64, ptr %13, align 8, !tbaa !18
  %88 = icmp eq i64 %85, %87
  %89 = load ptr, ptr %54, align 8, !tbaa !16
  br i1 %88, label %94, label %.thread1.i.i.i.i

.thread1.i.i.i.i:                                 ; preds = %.preheader.i.i.i.i
  %90 = getelementptr inbounds nuw i8, ptr %89, i64 %85
  %91 = load i8, ptr %86, align 1
  store i8 %91, ptr %90, align 1
  %92 = load i64, ptr %53, align 8, !tbaa !17
  %93 = add i64 %92, 1
  store i64 %93, ptr %53, align 8, !tbaa !17
  br label %.loopexit.i.i.i.i

94:                                               ; preds = %.preheader.i.i.i.i
  %95 = icmp eq ptr %89, null
  %96 = icmp eq i64 %85, 0
  %97 = or i1 %96, %95
  br i1 %97, label %105, label %98

98:                                               ; preds = %94
  %99 = load i32, ptr %55, align 8, !tbaa !12
  %100 = tail call i64 @"\01_write"(i32 noundef %99, ptr noundef nonnull %89, i64 noundef %85) #8
  store i64 0, ptr %53, align 8, !tbaa !17
  %101 = load i64, ptr %13, align 8, !tbaa !18
  %102 = load ptr, ptr %54, align 8, !tbaa !16
  %103 = icmp ne i64 %101, 0
  %104 = zext i1 %103 to i64
  br label %105

105:                                              ; preds = %98, %94
  %106 = phi ptr [ %102, %98 ], [ %89, %94 ]
  %107 = phi i64 [ 0, %98 ], [ %85, %94 ]
  %108 = phi i64 [ %104, %98 ], [ 0, %94 ]
  %109 = getelementptr inbounds nuw i8, ptr %106, i64 %107
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef align 1 %109, ptr noundef align 1 %86, i64 noundef %108, i1 noundef false) #8
  %110 = load i64, ptr %53, align 8, !tbaa !17
  %111 = add i64 %110, %108
  store i64 %111, ptr %53, align 8, !tbaa !17
  %112 = getelementptr inbounds nuw i8, ptr %86, i64 %108
  %113 = icmp eq i64 %108, 0
  br i1 %113, label %.preheader.i.i.i.i, label %.loopexit.i.i.i.i

.loopexit.i.i.i.i:                                ; preds = %105, %.thread1.i.i.i.i, %.loopexit2.i.i.i.i, %40, %.loopexit2.i.thread.i.i.i
  call void @llvm.lifetime.end.p0(ptr nonnull %3) #8
  br label %merge10.i.i.i

merge10.i.i.i:                                    ; preds = %.loopexit.i.i.i.i, %else27.i.i.i, %then26.i.i.i, %then17.i.i.i, %then8.i.i.i
  %114 = add nuw nsw i32 %4, 1
  %exitcond.not.i.i.i = icmp eq i32 %114, 10000001
  br i1 %exitcond.not.i.i.i, label %fizzbuzzbuffered_fizzbuzz.exit.i, label %tailrec.then.5.i.i.i

fizzbuzzbuffered_fizzbuzz.exit.i:                 ; preds = %merge10.i.i.i
  %115 = load ptr, ptr @fizzbuzzbuffered_out, align 8, !tbaa !19
  %116 = icmp eq ptr %115, null
  br i1 %116, label %fizzbuzzbuffered_main.exit, label %117

117:                                              ; preds = %fizzbuzzbuffered_fizzbuzz.exit.i
  %118 = getelementptr inbounds nuw i8, ptr %115, i64 16
  %119 = load ptr, ptr %118, align 8, !tbaa !16
  %120 = icmp eq ptr %119, null
  br i1 %120, label %fizzbuzzbuffered_main.exit, label %121

121:                                              ; preds = %117
  %122 = getelementptr inbounds nuw i8, ptr %115, i64 8
  %123 = load i64, ptr %122, align 8, !tbaa !17
  %124 = icmp eq i64 %123, 0
  br i1 %124, label %fizzbuzzbuffered_main.exit, label %125

125:                                              ; preds = %121
  %126 = getelementptr inbounds nuw i8, ptr %115, i64 24
  %127 = load i32, ptr %126, align 8, !tbaa !12
  %128 = tail call i64 @"\01_write"(i32 noundef %127, ptr noundef nonnull %119, i64 noundef %123) #8
  store i64 0, ptr %122, align 8, !tbaa !17
  br label %fizzbuzzbuffered_main.exit

fizzbuzzbuffered_main.exit:                       ; preds = %fizzbuzzbuffered_fizzbuzz.exit.i, %117, %121, %125
  %129 = load ptr, ptr @stdout_buffer, align 8, !tbaa !28
  %130 = icmp eq ptr %129, null
  br i1 %130, label %131, label %142

131:                                              ; preds = %fizzbuzzbuffered_main.exit
  %132 = tail call dereferenceable_or_null(32) ptr @malloc(i64 noundef 32) #7
  %133 = icmp eq ptr %132, null
  br i1 %133, label %134, label %135

134:                                              ; preds = %131
  tail call fastcc void @mml_panic()
  unreachable

135:                                              ; preds = %131
  store <2 x i64> <i64 8192, i64 0>, ptr %132, align 8, !tbaa !10
  %136 = getelementptr inbounds nuw i8, ptr %132, i64 24
  store i32 1, ptr %136, align 8, !tbaa !12
  %137 = tail call dereferenceable_or_null(8192) ptr @malloc(i64 noundef 8192) #7
  %138 = getelementptr inbounds nuw i8, ptr %132, i64 16
  store ptr %137, ptr %138, align 8, !tbaa !16
  %139 = icmp eq ptr %137, null
  br i1 %139, label %140, label %141

140:                                              ; preds = %135
  tail call fastcc void @mml_panic()
  unreachable

141:                                              ; preds = %135
  store ptr %132, ptr @stdout_buffer, align 8, !tbaa !28
  br label %146

142:                                              ; preds = %fizzbuzzbuffered_main.exit
  %143 = getelementptr inbounds nuw i8, ptr %129, i64 16
  %144 = load ptr, ptr %143, align 8, !tbaa !16
  %145 = icmp eq ptr %144, null
  br i1 %145, label %mml_sys_flush.exit, label %146

146:                                              ; preds = %142, %141
  %147 = phi ptr [ %132, %141 ], [ %129, %142 ]
  %148 = phi ptr [ %137, %141 ], [ %144, %142 ]
  %149 = getelementptr inbounds nuw i8, ptr %147, i64 8
  %150 = load i64, ptr %149, align 8, !tbaa !17
  %151 = icmp eq i64 %150, 0
  br i1 %151, label %mml_sys_flush.exit, label %152

152:                                              ; preds = %146
  %153 = getelementptr inbounds nuw i8, ptr %147, i64 24
  %154 = load i32, ptr %153, align 8, !tbaa !12
  %155 = tail call i64 @"\01_write"(i32 noundef %154, ptr noundef nonnull %148, i64 noundef %150) #8
  store i64 0, ptr %149, align 8, !tbaa !17
  br label %mml_sys_flush.exit

mml_sys_flush.exit:                               ; preds = %142, %146, %152
  ret i32 0
}

; Function Attrs: mustprogress nofree nounwind willreturn allockind("alloc,uninitialized") allocsize(0) memory(inaccessiblemem: readwrite, errnomem: write)
declare noalias noundef ptr @malloc(i64 noundef) local_unnamed_addr #1

; Function Attrs: cold noreturn nounwind ssp uwtable(sync)
define internal fastcc void @mml_panic() unnamed_addr #2 {
  %1 = tail call i64 @"\01_write"(i32 noundef 2, ptr noundef nonnull @.str.30, i64 noundef 7) #8
  %2 = tail call i64 @"\01_write"(i32 noundef 2, ptr noundef nonnull @.str.31, i64 noundef 13) #8
  %3 = tail call i64 @"\01_write"(i32 noundef 2, ptr noundef nonnull @.str.1, i64 noundef 1) #8
  tail call void @abort() #9
  unreachable
}

declare i64 @"\01_write"(i32 noundef, ptr noundef, i64 noundef) local_unnamed_addr #3

; Function Attrs: cold nofree noreturn nounwind
declare void @abort() local_unnamed_addr #4

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.umin.i64(i64, i64) #5

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #6

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #6

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #6

attributes #0 = { nounwind "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #1 = { mustprogress nofree nounwind willreturn allockind("alloc,uninitialized") allocsize(0) memory(inaccessiblemem: readwrite, errnomem: write) "alloc-family"="malloc" "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #2 = { cold noreturn nounwind ssp uwtable(sync) "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #3 = { "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #4 = { cold nofree noreturn nounwind "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #5 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #6 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #7 = { allocsize(0) }
attributes #8 = { nounwind }
attributes #9 = { cold noreturn nounwind }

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
!17 = !{!13, !11, i64 8}
!18 = !{!13, !11, i64 0}
!19 = !{!20, !20, i64 0}
!20 = !{!"Buffer", !21, i64 0}
!21 = !{!"MML TBAA Root"}
!22 = !{!4, !4, i64 0}
!23 = distinct !{!23, !24}
!24 = !{!"llvm.loop.mustprogress"}
!25 = distinct !{!25, !24, !26, !27}
!26 = !{!"llvm.loop.unroll.runtime.disable"}
!27 = !{!"llvm.loop.isvectorized", i32 1}
!28 = !{!15, !15, i64 0}
