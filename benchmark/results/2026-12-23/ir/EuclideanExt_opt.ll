; ModuleID = 'EuclideanExt_opt.bc'
source_filename = "llvm-link"
target datalayout = "e-m:o-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-n32:64-S128-Fn32"
target triple = "arm64-apple-macosx26.0.0"

@str.0 = private unnamed_addr constant [10 x i8] c"Checksum: ", align 1
@.str.1 = private unnamed_addr constant [2 x i8] c"\0A\00", align 1
@.str.22 = private unnamed_addr constant [8 x i8] c"panic: \00", align 1
@.str.23 = private unnamed_addr constant [14 x i8] c"out of memory\00", align 1
@stdout_buffer = internal unnamed_addr global ptr null, align 8
@.str.24 = private unnamed_addr constant [27 x i8] c"length exceeds Int32 range\00", align 1

; Function Attrs: nounwind
define internal void @euclideanext_main() local_unnamed_addr #0 {
entry:
  br label %tailrec.else.9.i.i.preheader.i

tailrec.else.9.i.i.preheader.i:                   ; preds = %euclideanext_mod_inverse.exit.i, %entry
  %0 = phi i32 [ 0, %entry ], [ %28, %euclideanext_mod_inverse.exit.i ]
  %1 = phi i32 [ 2, %entry ], [ %27, %euclideanext_mod_inverse.exit.i ]
  br label %tailrec.else.9.i.i.i

tailrec.else.9.i.i.i:                             ; preds = %merge13.i.i.i, %tailrec.else.9.i.i.preheader.i
  %2 = phi i32 [ %9, %merge13.i.i.i ], [ 1, %tailrec.else.9.i.i.preheader.i ]
  %3 = phi i32 [ %12, %merge13.i.i.i ], [ 65537, %tailrec.else.9.i.i.preheader.i ]
  %4 = phi i32 [ %11, %merge13.i.i.i ], [ %1, %tailrec.else.9.i.i.preheader.i ]
  %5 = and i32 %3, -2147483647
  %6 = icmp eq i32 %5, 1
  br i1 %6, label %then11.i.i.i, label %merge13.i.i.i

then11.i.i.i:                                     ; preds = %tailrec.else.9.i.i.i
  %7 = mul nsw i32 %4, %2
  %8 = srem i32 %7, 10007
  br label %merge13.i.i.i

merge13.i.i.i:                                    ; preds = %then11.i.i.i, %tailrec.else.9.i.i.i
  %9 = phi i32 [ %8, %then11.i.i.i ], [ %2, %tailrec.else.9.i.i.i ]
  %10 = mul nuw nsw i32 %4, %4
  %11 = urem i32 %10, 10007
  %12 = sdiv i32 %3, 2
  %.off.i.i.i = add nsw i32 %3, 1
  %13 = icmp ult i32 %.off.i.i.i, 3
  br i1 %13, label %tailrec.else.9.i.i1.i, label %tailrec.else.9.i.i.i

tailrec.else.9.i.i1.i:                            ; preds = %merge13.i.i.i, %tailrec.else.9.i.i1.i
  %14 = phi i32 [ %22, %tailrec.else.9.i.i1.i ], [ 0, %merge13.i.i.i ]
  %15 = phi i32 [ %14, %tailrec.else.9.i.i1.i ], [ 1, %merge13.i.i.i ]
  %16 = phi i32 [ %20, %tailrec.else.9.i.i1.i ], [ 10007, %merge13.i.i.i ]
  %17 = phi i32 [ %16, %tailrec.else.9.i.i1.i ], [ %9, %merge13.i.i.i ]
  %18 = sdiv i32 %17, %16
  %19 = mul nsw i32 %18, %16
  %20 = sub i32 %17, %19
  %21 = mul nsw i32 %18, %14
  %22 = sub i32 %15, %21
  %23 = icmp eq i32 %20, 0
  br i1 %23, label %euclideanext_mod_inverse.exit.i, label %tailrec.else.9.i.i1.i

euclideanext_mod_inverse.exit.i:                  ; preds = %tailrec.else.9.i.i1.i
  %24 = icmp slt i32 %14, 0
  %25 = add nsw i32 %14, 10007
  %26 = select i1 %24, i32 %25, i32 %14
  %27 = add nuw nsw i32 %1, 1
  %28 = add nsw i32 %26, %0
  %exitcond.i = icmp eq i32 %27, 10000
  br i1 %exitcond.i, label %euclideanext_rsa_bench_loop.exit, label %tailrec.else.9.i.i.preheader.i

euclideanext_rsa_bench_loop.exit:                 ; preds = %euclideanext_mod_inverse.exit.i
  %29 = tail call [2 x i64] @int_to_str(i32 %28)
  %.fca.1.extract.i = extractvalue [2 x i64] %29, 1
  %30 = inttoptr i64 %.fca.1.extract.i to ptr
  %.not.i.i = icmp eq i64 %.fca.1.extract.i, 0
  br i1 %.not.i.i, label %31, label %36

31:                                               ; preds = %euclideanext_rsa_bench_loop.exit
  %32 = tail call dereferenceable_or_null(11) ptr @malloc(i64 noundef 11) #10
  %33 = icmp eq ptr %32, null
  br i1 %33, label %34, label %euclideanext_op.plus_plus.2.exit.thread

34:                                               ; preds = %31
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.23)
  unreachable

euclideanext_op.plus_plus.2.exit.thread:          ; preds = %31
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 dereferenceable(10) %32, ptr noundef nonnull align 1 dereferenceable(10) @str.0, i64 noundef 10, i1 noundef false) #11
  %35 = getelementptr inbounds nuw i8, ptr %32, i64 10
  store i8 0, ptr %35, align 1, !tbaa !10
  br label %euclideanext__anon_140.exit

36:                                               ; preds = %euclideanext_rsa_bench_loop.exit
  %.fca.0.extract.i = extractvalue [2 x i64] %29, 0
  %sext = shl i64 %.fca.0.extract.i, 32
  %37 = ashr exact i64 %sext, 32
  %38 = add nsw i64 %37, 10
  %39 = icmp ugt i64 %38, 2147483647
  br i1 %39, label %40, label %41

40:                                               ; preds = %36
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.24)
  unreachable

41:                                               ; preds = %36
  %42 = add nsw i64 %37, 11
  %43 = tail call ptr @malloc(i64 noundef %42) #10
  %44 = icmp eq ptr %43, null
  br i1 %44, label %45, label %46

45:                                               ; preds = %41
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.23)
  unreachable

46:                                               ; preds = %41
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 dereferenceable(10) %43, ptr noundef nonnull align 1 dereferenceable(10) @str.0, i64 noundef 10, i1 noundef false) #11
  %47 = getelementptr inbounds nuw i8, ptr %43, i64 10
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %47, ptr noundef nonnull align 1 %30, i64 noundef %37, i1 noundef false) #11
  %48 = getelementptr inbounds nuw i8, ptr %43, i64 %38
  store i8 0, ptr %48, align 1, !tbaa !10
  tail call void @free(ptr noundef nonnull %30)
  br label %euclideanext__anon_140.exit

euclideanext__anon_140.exit:                      ; preds = %euclideanext_op.plus_plus.2.exit.thread, %46
  %.in.i.i11 = phi ptr [ %32, %euclideanext_op.plus_plus.2.exit.thread ], [ %43, %46 ]
  %.sroa.0.sroa.0.0.extract.trunc.i.i10 = phi i64 [ 10, %euclideanext_op.plus_plus.2.exit.thread ], [ %38, %46 ]
  %49 = ptrtoint ptr %.in.i.i11 to i64
  %.fca.0.insert.i4 = insertvalue [2 x i64] poison, i64 %.sroa.0.sroa.0.0.extract.trunc.i.i10, 0
  %.fca.1.insert.i5 = insertvalue [2 x i64] %.fca.0.insert.i4, i64 %49, 1
  tail call void @println([2 x i64] %.fca.1.insert.i5)
  tail call void @free(ptr noundef nonnull %.in.i.i11)
  ret void
}

; Function Attrs: nounwind
define noundef i32 @main(i32 %0, ptr nofree readnone captures(none) %1) local_unnamed_addr #0 {
entry:
  tail call void @euclideanext_main()
  tail call void @mml_sys_flush()
  ret i32 0
}

; Function Attrs: mustprogress nofree nounwind willreturn allockind("alloc,uninitialized") allocsize(0) memory(inaccessiblemem: readwrite, errnomem: write)
declare noalias noundef ptr @malloc(i64 noundef) local_unnamed_addr #1

; Function Attrs: cold noreturn nounwind ssp uwtable(sync)
define internal fastcc void @mml_panic(ptr noundef %0) unnamed_addr #2 {
  %2 = tail call i64 @"\01_write"(i32 noundef 2, ptr noundef nonnull @.str.22, i64 noundef 7) #11
  %3 = tail call i64 @strlen(ptr noundef nonnull dereferenceable(1) %0) #11
  %4 = tail call i64 @"\01_write"(i32 noundef 2, ptr noundef nonnull %0, i64 noundef %3) #11
  %5 = tail call i64 @"\01_write"(i32 noundef 2, ptr noundef nonnull @.str.1, i64 noundef 1) #11
  tail call void @abort() #12
  unreachable
}

declare i64 @"\01_write"(i32 noundef, ptr noundef, i64 noundef) local_unnamed_addr #3

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: read)
declare i64 @strlen(ptr noundef captures(none)) local_unnamed_addr #4

; Function Attrs: cold nofree noreturn nounwind
declare void @abort() local_unnamed_addr #5

; Function Attrs: nounwind ssp uwtable(sync)
define internal void @mml_sys_flush() local_unnamed_addr #6 {
  %1 = load ptr, ptr @stdout_buffer, align 8, !tbaa !11
  %2 = icmp eq ptr %1, null
  br i1 %2, label %3, label %14

3:                                                ; preds = %0
  %4 = tail call dereferenceable_or_null(32) ptr @malloc(i64 noundef 32) #10
  %5 = icmp eq ptr %4, null
  br i1 %5, label %6, label %7

6:                                                ; preds = %3
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.23)
  unreachable

7:                                                ; preds = %3
  store <2 x i64> <i64 8192, i64 0>, ptr %4, align 8, !tbaa !13
  %8 = getelementptr inbounds nuw i8, ptr %4, i64 24
  store i32 1, ptr %8, align 8, !tbaa !15
  %9 = tail call dereferenceable_or_null(8192) ptr @malloc(i64 noundef 8192) #10
  %10 = getelementptr inbounds nuw i8, ptr %4, i64 16
  store ptr %9, ptr %10, align 8, !tbaa !18
  %11 = icmp eq ptr %9, null
  br i1 %11, label %12, label %13

12:                                               ; preds = %7
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.23)
  unreachable

13:                                               ; preds = %7
  store ptr %4, ptr @stdout_buffer, align 8, !tbaa !11
  br label %18

14:                                               ; preds = %0
  %15 = getelementptr inbounds nuw i8, ptr %1, i64 16
  %16 = load ptr, ptr %15, align 8, !tbaa !18
  %17 = icmp eq ptr %16, null
  br i1 %17, label %28, label %18

18:                                               ; preds = %13, %14
  %19 = phi ptr [ %4, %13 ], [ %1, %14 ]
  %20 = phi ptr [ %9, %13 ], [ %16, %14 ]
  %21 = getelementptr inbounds nuw i8, ptr %19, i64 8
  %22 = load i64, ptr %21, align 8, !tbaa !19
  %23 = icmp eq i64 %22, 0
  br i1 %23, label %28, label %24

24:                                               ; preds = %18
  %25 = getelementptr inbounds nuw i8, ptr %19, i64 24
  %26 = load i32, ptr %25, align 8, !tbaa !15
  %27 = tail call i64 @"\01_write"(i32 noundef %26, ptr noundef nonnull %20, i64 noundef %22) #11
  store i64 0, ptr %21, align 8, !tbaa !19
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

; Function Attrs: mustprogress nounwind willreturn allockind("free") memory(argmem: readwrite, inaccessiblemem: readwrite)
declare void @free(ptr allocptr noundef captures(none)) local_unnamed_addr #9

; Function Attrs: nounwind ssp uwtable(sync)
define internal void @println([2 x i64] %0) local_unnamed_addr #6 {
  %2 = extractvalue [2 x i64] %0, 0
  %3 = extractvalue [2 x i64] %0, 1
  %4 = inttoptr i64 %3 to ptr
  %5 = load ptr, ptr @stdout_buffer, align 8, !tbaa !11
  %6 = icmp eq ptr %5, null
  br i1 %6, label %7, label %18

7:                                                ; preds = %1
  %8 = tail call dereferenceable_or_null(32) ptr @malloc(i64 noundef 32) #10
  %9 = icmp eq ptr %8, null
  br i1 %9, label %10, label %11

10:                                               ; preds = %7
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.23)
  unreachable

11:                                               ; preds = %7
  store <2 x i64> <i64 8192, i64 0>, ptr %8, align 8, !tbaa !13
  %12 = getelementptr inbounds nuw i8, ptr %8, i64 24
  store i32 1, ptr %12, align 8, !tbaa !15
  %13 = tail call dereferenceable_or_null(8192) ptr @malloc(i64 noundef 8192) #10
  %14 = getelementptr inbounds nuw i8, ptr %8, i64 16
  store ptr %13, ptr %14, align 8, !tbaa !18
  %15 = icmp eq ptr %13, null
  br i1 %15, label %16, label %17

16:                                               ; preds = %11
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.23)
  unreachable

17:                                               ; preds = %11
  store ptr %8, ptr @stdout_buffer, align 8, !tbaa !11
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
  %26 = load i64, ptr %25, align 8, !tbaa !19
  br label %.loopexit10

27:                                               ; preds = %18
  %28 = ashr exact i64 %20, 32
  %29 = getelementptr inbounds nuw i8, ptr %19, i64 8
  %30 = getelementptr inbounds nuw i8, ptr %19, i64 16
  %31 = getelementptr inbounds nuw i8, ptr %19, i64 24
  %32 = load i64, ptr %29, align 8, !tbaa !19
  br label %33

33:                                               ; preds = %27, %49
  %34 = phi i64 [ %57, %49 ], [ %32, %27 ]
  %35 = phi i64 [ %59, %49 ], [ %28, %27 ]
  %36 = phi ptr [ %58, %49 ], [ %4, %27 ]
  %37 = load i64, ptr %19, align 8, !tbaa !20
  %38 = icmp eq i64 %34, %37
  %39 = load ptr, ptr %30, align 8, !tbaa !18
  br i1 %38, label %40, label %49

40:                                               ; preds = %33
  %41 = icmp eq ptr %39, null
  %42 = icmp eq i64 %34, 0
  %43 = or i1 %42, %41
  br i1 %43, label %49, label %44

44:                                               ; preds = %40
  %45 = load i32, ptr %31, align 8, !tbaa !15
  %46 = tail call i64 @"\01_write"(i32 noundef %45, ptr noundef nonnull %39, i64 noundef %34) #11
  store i64 0, ptr %29, align 8, !tbaa !19
  %47 = load i64, ptr %19, align 8, !tbaa !20
  %48 = load ptr, ptr %30, align 8, !tbaa !18
  br label %49

49:                                               ; preds = %44, %40, %33
  %50 = phi ptr [ %48, %44 ], [ %39, %40 ], [ %39, %33 ]
  %51 = phi i64 [ 0, %44 ], [ %34, %40 ], [ %34, %33 ]
  %52 = phi i64 [ %47, %44 ], [ %34, %40 ], [ %37, %33 ]
  %53 = sub i64 %52, %51
  %54 = tail call i64 @llvm.umin.i64(i64 %35, i64 %53)
  %55 = getelementptr inbounds nuw i8, ptr %50, i64 %51
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef align 1 %55, ptr noundef align 1 %36, i64 noundef %54, i1 noundef false) #11
  %56 = load i64, ptr %29, align 8, !tbaa !19
  %57 = add i64 %56, %54
  store i64 %57, ptr %29, align 8, !tbaa !19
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
  %68 = load i64, ptr %19, align 8, !tbaa !20
  %69 = icmp eq i64 %66, %68
  %70 = load ptr, ptr %63, align 8, !tbaa !18
  br i1 %69, label %75, label %.thread

.thread:                                          ; preds = %65
  %71 = getelementptr inbounds nuw i8, ptr %70, i64 %66
  %72 = load i8, ptr %67, align 1
  store i8 %72, ptr %71, align 1
  %73 = load i64, ptr %62, align 8, !tbaa !19
  %74 = add i64 %73, 1
  store i64 %74, ptr %62, align 8, !tbaa !19
  br label %.loopexit

75:                                               ; preds = %65
  %76 = icmp eq ptr %70, null
  %77 = icmp eq i64 %66, 0
  %78 = or i1 %77, %76
  br i1 %78, label %86, label %79

79:                                               ; preds = %75
  %80 = load i32, ptr %64, align 8, !tbaa !15
  %81 = tail call i64 @"\01_write"(i32 noundef %80, ptr noundef nonnull %70, i64 noundef %66) #11
  store i64 0, ptr %62, align 8, !tbaa !19
  %82 = load i64, ptr %19, align 8, !tbaa !20
  %83 = load ptr, ptr %63, align 8, !tbaa !18
  %84 = icmp ne i64 %82, 0
  %85 = zext i1 %84 to i64
  br label %86

86:                                               ; preds = %79, %75
  %87 = phi ptr [ %83, %79 ], [ %70, %75 ]
  %88 = phi i64 [ 0, %79 ], [ %66, %75 ]
  %89 = phi i64 [ %85, %79 ], [ 0, %75 ]
  %90 = getelementptr inbounds nuw i8, ptr %87, i64 %88
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef align 1 %90, ptr noundef align 1 %67, i64 noundef %89, i1 noundef false) #11
  %91 = load i64, ptr %62, align 8, !tbaa !19
  %92 = add i64 %91, %89
  store i64 %92, ptr %62, align 8, !tbaa !19
  %93 = getelementptr inbounds nuw i8, ptr %67, i64 %89
  %94 = icmp eq i64 %89, 0
  br i1 %94, label %65, label %.loopexit

.loopexit:                                        ; preds = %86, %.thread
  ret void
}

; Function Attrs: nounwind ssp uwtable(sync)
define internal [2 x i64] @int_to_str(i32 noundef %0) local_unnamed_addr #6 {
  %2 = alloca [10 x i8], align 1
  %3 = alloca [12 x i8], align 1
  call void @llvm.lifetime.start.p0(ptr nonnull %3) #11
  call void @llvm.lifetime.start.p0(ptr nonnull %2) #11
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
  br i1 %22, label %23, label %12, !llvm.loop !21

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
  br i1 %55, label %56, label %34, !llvm.loop !23

56:                                               ; preds = %34
  %57 = or disjoint i64 %33, %10
  %58 = icmp eq i64 %20, %33
  br i1 %58, label %.loopexit, label %59

59:                                               ; preds = %56
  %60 = and i64 %20, 63
  %61 = and i64 %20, 56
  %62 = icmp eq i64 %61, 0
  br i1 %62, label %.preheader, label %63, !prof !26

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
  br i1 %75, label %76, label %66, !llvm.loop !27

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
  br i1 %88, label %.loopexit, label %80, !llvm.loop !28

.loopexit:                                        ; preds = %80, %56, %76, %26, %23
  %89 = phi i64 [ 0, %23 ], [ %10, %26 ], [ %78, %76 ], [ %57, %56 ], [ %86, %80 ]
  call void @llvm.lifetime.end.p0(ptr nonnull %2) #11
  %90 = add i64 %89, 1
  %91 = tail call ptr @malloc(i64 noundef %90) #10
  %92 = icmp eq ptr %91, null
  br i1 %92, label %93, label %94

93:                                               ; preds = %.loopexit
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.23)
  unreachable

94:                                               ; preds = %.loopexit
  call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %91, ptr noundef nonnull align 1 %3, i64 noundef %89, i1 noundef false) #11
  %95 = getelementptr inbounds nuw i8, ptr %91, i64 %89
  store i8 0, ptr %95, align 1, !tbaa !10
  call void @llvm.lifetime.end.p0(ptr nonnull %3) #11
  %96 = and i64 %89, 4294967295
  %97 = insertvalue [2 x i64] poison, i64 %96, 0
  %98 = ptrtoint ptr %91 to i64
  %99 = insertvalue [2 x i64] %97, i64 %98, 1
  ret [2 x i64] %99
}

attributes #0 = { nounwind "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #1 = { mustprogress nofree nounwind willreturn allockind("alloc,uninitialized") allocsize(0) memory(inaccessiblemem: readwrite, errnomem: write) "alloc-family"="malloc" "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #2 = { cold noreturn nounwind ssp uwtable(sync) "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #3 = { "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #4 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: read) "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #5 = { cold nofree noreturn nounwind "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #6 = { nounwind ssp uwtable(sync) "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #7 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #8 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #9 = { mustprogress nounwind willreturn allockind("free") memory(argmem: readwrite, inaccessiblemem: readwrite) "alloc-family"="malloc" "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #10 = { allocsize(0) }
attributes #11 = { nounwind }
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
!11 = !{!12, !12, i64 0}
!12 = !{!"any pointer", !4, i64 0}
!13 = !{!14, !14, i64 0}
!14 = !{!"long", !4, i64 0}
!15 = !{!16, !3, i64 24}
!16 = !{!"", !14, i64 0, !14, i64 8, !17, i64 16, !3, i64 24}
!17 = !{!"p1 omnipotent char", !12, i64 0}
!18 = !{!16, !17, i64 16}
!19 = !{!16, !14, i64 8}
!20 = !{!16, !14, i64 0}
!21 = distinct !{!21, !22}
!22 = !{!"llvm.loop.mustprogress"}
!23 = distinct !{!23, !22, !24, !25}
!24 = !{!"llvm.loop.isvectorized", i32 1}
!25 = !{!"llvm.loop.unroll.runtime.disable"}
!26 = !{!"branch_weights", i32 8, i32 56}
!27 = distinct !{!27, !22, !24, !25}
!28 = distinct !{!28, !22, !25, !24}
