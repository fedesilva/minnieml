; ModuleID = 'Sieve_opt.bc'
source_filename = "llvm-link"
target datalayout = "e-m:o-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-n32:64-S128-Fn32"
target triple = "arm64-apple-macosx26.0.0"

%struct.Array = type { i32, ptr }
%struct.iovec = type { ptr, i64 }

@str.0 = private constant [43 x i8] c"Usage: sieve [limit between 2 and 10000000]", align 1
@str.1 = private unnamed_addr constant [14 x i8] c"Primes found: ", align 1
@.str.1 = private unnamed_addr constant [2 x i8] c"\0A\00", align 1
@.str.18 = private unnamed_addr constant [25 x i8] c"str_to_int: empty string\00", align 1
@.str.19 = private unnamed_addr constant [33 x i8] c"str_to_int: no digits after sign\00", align 1
@.str.20 = private unnamed_addr constant [32 x i8] c"str_to_int: non-digit character\00", align 1
@.str.21 = private unnamed_addr constant [33 x i8] c"str_to_int: integer out of range\00", align 1
@.str.23 = private unnamed_addr constant [17 x i8] c"division by zero\00", align 1
@.str.26 = private unnamed_addr constant [22 x i8] c"negative array length\00", align 1
@__stderrp = external local_unnamed_addr global ptr, align 8
@.str.30 = private unnamed_addr constant [8 x i8] c"panic: \00", align 1
@.str.31 = private unnamed_addr constant [14 x i8] c"out of memory\00", align 1
@stdout_buffer = internal unnamed_addr global ptr null, align 8
@.str.32 = private unnamed_addr constant [27 x i8] c"length exceeds Int32 range\00", align 1
@.str.33 = private unnamed_addr constant [44 x i8] c"Array index out of bounds: %d (length: %d)\0A\00", align 1

; Function Attrs: inlinehint nounwind
define internal fastcc void @sieve__anon_149(%struct.Array %0) unnamed_addr #0 {
entry:
  %1 = alloca [2 x %struct.iovec], align 8
  %.fca.0.extract = extractvalue %struct.Array %0, 0
  %.fca.1.extract = extractvalue %struct.Array %0, 1
  %2 = load ptr, ptr @stdout_buffer, align 8, !tbaa !10
  %3 = icmp eq ptr %2, null
  br i1 %3, label %4, label %16

4:                                                ; preds = %entry
  %5 = tail call dereferenceable_or_null(32) ptr @malloc(i64 noundef 32) #15
  %6 = icmp eq ptr %5, null
  br i1 %6, label %7, label %8

7:                                                ; preds = %4
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

8:                                                ; preds = %4
  store i64 8192, ptr %5, align 8, !tbaa !12
  %9 = getelementptr inbounds nuw i8, ptr %5, i64 8
  store i64 0, ptr %9, align 8, !tbaa !16
  %10 = getelementptr inbounds nuw i8, ptr %5, i64 24
  store i32 1, ptr %10, align 8, !tbaa !17
  %11 = tail call dereferenceable_or_null(8192) ptr @malloc(i64 noundef 8192) #15
  %12 = getelementptr inbounds nuw i8, ptr %5, i64 16
  store ptr %11, ptr %12, align 8, !tbaa !18
  %13 = icmp eq ptr %11, null
  br i1 %13, label %14, label %15

14:                                               ; preds = %8
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

15:                                               ; preds = %8
  store ptr %5, ptr @stdout_buffer, align 8, !tbaa !10
  br label %16

16:                                               ; preds = %15, %entry
  %17 = load ptr, ptr @stdout_buffer, align 8, !tbaa !10
  %18 = icmp eq ptr %17, null
  br i1 %18, label %80, label %19

19:                                               ; preds = %16
  %20 = icmp ne ptr %.fca.1.extract, null
  %21 = icmp ne i32 %.fca.0.extract, 0
  %22 = and i1 %20, %21
  br i1 %22, label %23, label %.loopexit8.i

23:                                               ; preds = %19
  %24 = sext i32 %.fca.0.extract to i64
  %25 = getelementptr inbounds nuw i8, ptr %17, i64 8
  %26 = getelementptr inbounds nuw i8, ptr %17, i64 16
  %27 = getelementptr inbounds nuw i8, ptr %17, i64 24
  br label %28

28:                                               ; preds = %42, %23
  %29 = phi i64 [ %52, %42 ], [ %24, %23 ]
  %30 = phi ptr [ %51, %42 ], [ %.fca.1.extract, %23 ]
  %31 = load i64, ptr %25, align 8, !tbaa !16
  %32 = load i64, ptr %17, align 8, !tbaa !12
  %33 = icmp eq i64 %31, %32
  br i1 %33, label %34, label %42

34:                                               ; preds = %28
  %35 = load ptr, ptr %26, align 8, !tbaa !18
  %36 = icmp eq ptr %35, null
  %37 = icmp eq i64 %31, 0
  %38 = or i1 %37, %36
  br i1 %38, label %42, label %39

39:                                               ; preds = %34
  %40 = load i32, ptr %27, align 8, !tbaa !17
  %41 = tail call i64 @"\01_write"(i32 noundef %40, ptr noundef nonnull %35, i64 noundef %31) #16
  store i64 0, ptr %25, align 8, !tbaa !16
  br label %42

42:                                               ; preds = %39, %34, %28
  %43 = load i64, ptr %17, align 8, !tbaa !12
  %44 = load i64, ptr %25, align 8, !tbaa !16
  %45 = sub i64 %43, %44
  %46 = tail call i64 @llvm.umin.i64(i64 %29, i64 %45)
  %47 = load ptr, ptr %26, align 8, !tbaa !18
  %48 = getelementptr inbounds nuw i8, ptr %47, i64 %44
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef align 1 %48, ptr noundef align 1 %30, i64 noundef %46, i1 noundef false) #16
  %49 = load i64, ptr %25, align 8, !tbaa !16
  %50 = add i64 %49, %46
  store i64 %50, ptr %25, align 8, !tbaa !16
  %51 = getelementptr inbounds nuw i8, ptr %30, i64 %46
  %52 = sub i64 %29, %46
  %53 = icmp eq i64 %52, 0
  br i1 %53, label %.loopexit8.i, label %28

.loopexit8.i:                                     ; preds = %42, %19
  %54 = getelementptr inbounds nuw i8, ptr %17, i64 8
  %55 = getelementptr inbounds nuw i8, ptr %17, i64 16
  %56 = getelementptr inbounds nuw i8, ptr %17, i64 24
  br label %57

57:                                               ; preds = %70, %.loopexit8.i
  %58 = phi ptr [ @.str.1, %.loopexit8.i ], [ %79, %70 ]
  %59 = load i64, ptr %54, align 8, !tbaa !16
  %60 = load i64, ptr %17, align 8, !tbaa !12
  %61 = icmp eq i64 %59, %60
  br i1 %61, label %62, label %70

62:                                               ; preds = %57
  %63 = load ptr, ptr %55, align 8, !tbaa !18
  %64 = icmp eq ptr %63, null
  %65 = icmp eq i64 %59, 0
  %66 = or i1 %65, %64
  br i1 %66, label %70, label %67

67:                                               ; preds = %62
  %68 = load i32, ptr %56, align 8, !tbaa !17
  %69 = tail call i64 @"\01_write"(i32 noundef %68, ptr noundef nonnull %63, i64 noundef %59) #16
  store i64 0, ptr %54, align 8, !tbaa !16
  br label %70

70:                                               ; preds = %67, %62, %57
  %71 = load i64, ptr %17, align 8, !tbaa !12
  %72 = load i64, ptr %54, align 8, !tbaa !16
  %73 = icmp ne i64 %71, %72
  %74 = zext i1 %73 to i64
  %75 = load ptr, ptr %55, align 8, !tbaa !18
  %76 = getelementptr inbounds nuw i8, ptr %75, i64 %72
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef align 1 %76, ptr noundef align 1 %58, i64 noundef %74, i1 noundef false) #16
  %77 = load i64, ptr %54, align 8, !tbaa !16
  %78 = add i64 %77, %74
  store i64 %78, ptr %54, align 8, !tbaa !16
  %79 = getelementptr inbounds nuw i8, ptr %58, i64 %74
  br i1 %73, label %println.exit, label %57

80:                                               ; preds = %16
  %81 = icmp eq ptr %.fca.1.extract, null
  br i1 %81, label %88, label %82

82:                                               ; preds = %80
  call void @llvm.lifetime.start.p0(ptr nonnull %1) #16
  store ptr %.fca.1.extract, ptr %1, align 8, !tbaa !19
  %83 = sext i32 %.fca.0.extract to i64
  %84 = getelementptr inbounds nuw i8, ptr %1, i64 8
  store i64 %83, ptr %84, align 8, !tbaa !21
  %85 = getelementptr inbounds nuw i8, ptr %1, i64 16
  store ptr @.str.1, ptr %85, align 8, !tbaa !19
  %86 = getelementptr inbounds nuw i8, ptr %1, i64 24
  store i64 1, ptr %86, align 8, !tbaa !21
  %87 = call i64 @"\01_writev"(i32 noundef 1, ptr noundef nonnull %1, i32 noundef 2) #16
  call void @llvm.lifetime.end.p0(ptr nonnull %1) #16
  br label %println.exit

88:                                               ; preds = %80
  %89 = tail call i64 @"\01_write"(i32 noundef 1, ptr noundef nonnull @.str.1, i64 noundef 1) #16
  br label %println.exit

println.exit:                                     ; preds = %70, %82, %88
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
  br i1 %6, label %13, label %7

7:                                                ; preds = %entry
  %8 = zext nneg i32 %5 to i64
  %9 = shl nuw nsw i64 %8, 4
  %10 = tail call ptr @malloc(i64 noundef %9) #15
  %11 = icmp eq ptr %10, null
  br i1 %11, label %12, label %13

12:                                               ; preds = %7
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

13:                                               ; preds = %7, %entry
  %14 = phi ptr [ null, %entry ], [ %10, %7 ]
  %15 = icmp sgt i32 %0, 1
  br i1 %15, label %16, label %sieve__anon_156.exit

16:                                               ; preds = %13
  %17 = zext nneg i32 %5 to i64
  br label %18

18:                                               ; preds = %37, %16
  %19 = phi i64 [ 0, %16 ], [ %20, %37 ]
  %20 = add nuw nsw i64 %19, 1
  %21 = getelementptr inbounds nuw [8 x i8], ptr %1, i64 %20
  %22 = load ptr, ptr %21, align 8, !tbaa !22
  %23 = tail call i64 @strlen(ptr noundef nonnull dereferenceable(1) %22) #16
  %24 = icmp ugt i64 %23, 2147483647
  br i1 %24, label %25, label %26

25:                                               ; preds = %18
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.32)
  unreachable

26:                                               ; preds = %18
  %27 = getelementptr inbounds nuw [16 x i8], ptr %14, i64 %19
  %28 = icmp eq i64 %23, 0
  br i1 %28, label %37, label %29

29:                                               ; preds = %26
  %30 = add nuw nsw i64 %23, 1
  %31 = tail call ptr @malloc(i64 noundef %30) #15
  %32 = icmp eq ptr %31, null
  br i1 %32, label %33, label %34

33:                                               ; preds = %29
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

34:                                               ; preds = %29
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %31, ptr noundef nonnull align 1 %22, i64 noundef %23, i1 noundef false) #16
  %35 = getelementptr inbounds nuw i8, ptr %31, i64 %23
  store i8 0, ptr %35, align 1, !tbaa !23
  %36 = ptrtoint ptr %31 to i64
  br label %37

37:                                               ; preds = %34, %26
  %38 = phi i64 [ %23, %34 ], [ 0, %26 ]
  %39 = phi i64 [ %36, %34 ], [ 0, %26 ]
  store i64 %38, ptr %27, align 8
  %40 = getelementptr inbounds nuw i8, ptr %27, i64 8
  store i64 %39, ptr %40, align 8, !tbaa !22
  %41 = icmp eq i64 %20, %17
  br i1 %41, label %sieve__anon_156.exit, label %18, !llvm.loop !24

sieve__anon_156.exit:                             ; preds = %37, %13
  %42 = icmp sgt i32 %0, 1
  br i1 %42, label %sieve_array_get__instance_15.exit.i, label %merge5.i

sieve_array_get__instance_15.exit.i:              ; preds = %sieve__anon_156.exit
  %old.i.i = load %struct.Array, ptr %14, align 8
  %.fca.0.extract.i.i = extractvalue %struct.Array %old.i.i, 0
  %.fca.1.extract.i.i = extractvalue %struct.Array %old.i.i, 1
  %.sroa.0.0.insert.ext.i.i = zext i32 %.fca.0.extract.i.i to i64
  %43 = icmp eq ptr %.fca.1.extract.i.i, null
  %44 = icmp eq i32 %.fca.0.extract.i.i, 0
  %45 = select i1 %43, i1 true, i1 %44
  br i1 %45, label %46, label %47

46:                                               ; preds = %sieve_array_get__instance_15.exit.i
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.18)
  unreachable

47:                                               ; preds = %sieve_array_get__instance_15.exit.i
  %48 = load i8, ptr %.fca.1.extract.i.i, align 1, !tbaa !23
  switch i8 %48, label %52 [
    i8 45, label %49
    i8 43, label %49
  ]

49:                                               ; preds = %47, %47
  %50 = icmp eq i8 %48, 45
  %51 = select i1 %50, i32 -1, i32 1
  br label %52

52:                                               ; preds = %49, %47
  %53 = phi i32 [ %51, %49 ], [ 1, %47 ]
  %54 = phi i32 [ 1, %49 ], [ 0, %47 ]
  %55 = icmp slt i32 %54, %.fca.0.extract.i.i
  br i1 %55, label %57, label %56

56:                                               ; preds = %52
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.19)
  unreachable

57:                                               ; preds = %52
  %58 = icmp slt i32 %53, 0
  %59 = select i1 %58, i64 2147483648, i64 2147483647
  %60 = zext nneg i32 %54 to i64
  br label %61

61:                                               ; preds = %76, %57
  %62 = phi i64 [ %60, %57 ], [ %79, %76 ]
  %63 = phi i64 [ 0, %57 ], [ %78, %76 ]
  %64 = getelementptr inbounds nuw i8, ptr %.fca.1.extract.i.i, i64 %62
  %65 = load i8, ptr %64, align 1, !tbaa !23
  %66 = add i8 %65, -58
  %67 = icmp ult i8 %66, -10
  br i1 %67, label %68, label %69

68:                                               ; preds = %61
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.20)
  unreachable

69:                                               ; preds = %61
  %70 = add nsw i8 %65, -48
  %71 = zext nneg i8 %70 to i64
  %72 = sub nuw nsw i64 %59, %71
  %73 = udiv i64 %72, 10
  %74 = icmp sgt i64 %63, %73
  br i1 %74, label %75, label %76

75:                                               ; preds = %69
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.21)
  unreachable

76:                                               ; preds = %69
  %77 = mul nsw i64 %63, 10
  %78 = add nsw i64 %77, %71
  %79 = add nuw nsw i64 %62, 1
  %80 = icmp eq i64 %79, %.sroa.0.0.insert.ext.i.i
  br i1 %80, label %sieve__anon_146.exit.i, label %61, !llvm.loop !27

sieve__anon_146.exit.i:                           ; preds = %76
  %81 = trunc i64 %78 to i32
  %82 = mul i32 %53, %81
  br label %merge5.i

merge5.i:                                         ; preds = %sieve__anon_146.exit.i, %sieve__anon_156.exit
  %83 = phi i32 [ %82, %sieve__anon_146.exit.i ], [ 10000000, %sieve__anon_156.exit ]
  %84 = icmp sgt i32 %0, 2
  %85 = add i32 %83, -10000001
  %or.cond.i = icmp ult i32 %85, -9999999
  %or.cond36.i = select i1 %84, i1 true, i1 %or.cond.i
  br i1 %or.cond36.i, label %then20.i, label %else21.i

then20.i:                                         ; preds = %merge5.i
  tail call fastcc void @sieve__anon_149(%struct.Array { i32 43, ptr @str.0 })
  br label %sieve_main.exit

else21.i:                                         ; preds = %merge5.i
  %86 = add nuw nsw i32 %83, 1
  %87 = lshr i32 %86, 1
  %88 = icmp slt i32 %83, -2
  br i1 %88, label %89, label %90

89:                                               ; preds = %else21.i
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.26)
  unreachable

90:                                               ; preds = %else21.i
  %91 = icmp eq i32 %83, 0
  br i1 %91, label %__mml_array_allocate.exit.i.i.i.i, label %92

92:                                               ; preds = %90
  %93 = shl nuw nsw i32 %87, 2
  %94 = zext nneg i32 %93 to i64
  %95 = tail call ptr @malloc(i64 noundef %94) #15
  %96 = icmp eq ptr %95, null
  br i1 %96, label %97, label %__mml_array_allocate.exit.i.i.i.i

97:                                               ; preds = %92
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

__mml_array_allocate.exit.i.i.i.i:                ; preds = %92, %90
  %98 = phi ptr [ null, %90 ], [ %95, %92 ]
  br i1 %91, label %sieve_array_new__instance_31.exit.i.i, label %visit.preheader.i.i.i.i

visit.preheader.i.i.i.i:                          ; preds = %__mml_array_allocate.exit.i.i.i.i
  %99 = shl nuw nsw i32 %87, 2
  %100 = zext nneg i32 %99 to i64
  tail call void @llvm.memset.p0.i64(ptr align 4 %98, i8 0, i64 %100, i1 false)
  br label %sieve_array_new__instance_31.exit.i.i

sieve_array_new__instance_31.exit.i.i:            ; preds = %visit.preheader.i.i.i.i, %__mml_array_allocate.exit.i.i.i.i
  %101 = icmp sgt i32 %83, 0
  br i1 %101, label %tailrec.then.7.lr.ph.i.i.i, label %sieve_init_sieve.exit.i.i

tailrec.then.7.lr.ph.i.i.i:                       ; preds = %sieve_array_new__instance_31.exit.i.i
  %102 = zext nneg i32 %87 to i64
  tail call void @llvm.experimental.memset.pattern.p0.i32.i64(ptr align 4 %98, i32 1, i64 %102, i1 false)
  br label %sieve_init_sieve.exit.i.i

sieve_init_sieve.exit.i.i:                        ; preds = %tailrec.then.7.lr.ph.i.i.i, %sieve_array_new__instance_31.exit.i.i
  br i1 %91, label %103, label %sieve_array_set__instance_27.exit.i.i

103:                                              ; preds = %sieve_init_sieve.exit.i.i
  tail call fastcc void @array_index_fail() #17
  unreachable

sieve_array_set__instance_27.exit.i.i:            ; preds = %sieve_init_sieve.exit.i.i
  store i32 0, ptr %98, align 4
  %104 = lshr i32 %83, 1
  br label %loop.header.i.i.i

loop.header.i.i.i:                                ; preds = %__mml_int_divide.exit.i.i.i, %sieve_array_set__instance_27.exit.i.i
  %105 = phi i32 [ %104, %sieve_array_set__instance_27.exit.i.i ], [ %110, %__mml_int_divide.exit.i.i.i ]
  %106 = icmp eq i32 %105, 0
  br i1 %106, label %107, label %__mml_int_divide.exit.i.i.i

107:                                              ; preds = %loop.header.i.i.i
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.23)
  unreachable

__mml_int_divide.exit.i.i.i:                      ; preds = %loop.header.i.i.i
  %108 = sdiv i32 %83, %105
  %109 = add i32 %108, %105
  %110 = sdiv i32 %109, 2
  %111 = icmp slt i32 %110, %105
  br i1 %111, label %loop.header.i.i.i, label %sieve_isqrt.exit.i.i

sieve_isqrt.exit.i.i:                             ; preds = %__mml_int_divide.exit.i.i.i
  %.not6.i.i.i = icmp slt i32 %105, 3
  br i1 %.not6.i.i.i, label %sieve_sieve_loop.exit.i.i, label %tailrec.then.9.lr.ph.i.i.i

tailrec.then.9.lr.ph.i.i.i:                       ; preds = %sieve_isqrt.exit.i.i
  %112 = lshr i32 %105, 1
  br label %tailrec.then.9.i.i.i

tailrec.then.9.i.i.i:                             ; preds = %sieve_clear_multiples.exit.i.i.i, %tailrec.then.9.lr.ph.i.i.i
  %113 = phi i32 [ 3, %tailrec.then.9.lr.ph.i.i.i ], [ %130, %sieve_clear_multiples.exit.i.i.i ]
  %114 = sdiv i32 %113, 2
  %115 = icmp sgt i32 %114, %112
  br i1 %115, label %sieve_find_next_prime.exit.i.i.i, label %tailrec.else.7.i.i.i.i

tailrec.else.7.i.i.i.i:                           ; preds = %tailrec.then.9.i.i.i, %tailrec.else.10.i.i.i.i
  %116 = phi i32 [ %119, %tailrec.else.10.i.i.i.i ], [ %114, %tailrec.then.9.i.i.i ]
  %117 = sext i32 %116 to i64
  %slot.i.i.i.i.i = getelementptr inbounds [4 x i8], ptr %98, i64 %117
  %old.i.i.i.i.i = load i32, ptr %slot.i.i.i.i.i, align 4
  %118 = icmp eq i32 %old.i.i.i.i.i, 1
  br i1 %118, label %sieve_find_next_prime.exit.i.i.i, label %tailrec.else.10.i.i.i.i

tailrec.else.10.i.i.i.i:                          ; preds = %tailrec.else.7.i.i.i.i
  %119 = add i32 %116, 1
  %120 = icmp sgt i32 %119, %112
  br i1 %120, label %sieve_find_next_prime.exit.i.i.i, label %tailrec.else.7.i.i.i.i

sieve_find_next_prime.exit.i.i.i:                 ; preds = %tailrec.else.10.i.i.i.i, %tailrec.else.7.i.i.i.i, %tailrec.then.9.i.i.i
  %common.ret.op.i.i.i.i = phi i32 [ 0, %tailrec.then.9.i.i.i ], [ 0, %tailrec.else.10.i.i.i.i ], [ %116, %tailrec.else.7.i.i.i.i ]
  %.not3.i.i.i = icmp eq i32 %common.ret.op.i.i.i.i, 0
  br i1 %.not3.i.i.i, label %sieve_sieve_loop.exit.i.i, label %tailrec.then.14.i.i.i

tailrec.then.14.i.i.i:                            ; preds = %sieve_find_next_prime.exit.i.i.i
  %121 = shl i32 %common.ret.op.i.i.i.i, 1
  %122 = or disjoint i32 %121, 1
  %123 = mul i32 %122, %122
  %124 = sdiv i32 %123, 2
  %125 = icmp slt i32 %124, %87
  br i1 %125, label %tailrec.then.9.i.i.i.i, label %sieve_clear_multiples.exit.i.i.i

tailrec.then.9.i.i.i.i:                           ; preds = %tailrec.then.14.i.i.i, %tailrec.then.9.i.i.i.i
  %126 = phi i32 [ %128, %tailrec.then.9.i.i.i.i ], [ %124, %tailrec.then.14.i.i.i ]
  %127 = sext i32 %126 to i64
  %slot.i.i5.i.i.i = getelementptr inbounds [4 x i8], ptr %98, i64 %127
  store i32 0, ptr %slot.i.i5.i.i.i, align 4
  %128 = add i32 %126, %122
  %129 = icmp slt i32 %128, %87
  br i1 %129, label %tailrec.then.9.i.i.i.i, label %sieve_clear_multiples.exit.i.i.i

sieve_clear_multiples.exit.i.i.i:                 ; preds = %tailrec.then.9.i.i.i.i, %tailrec.then.14.i.i.i
  %130 = add i32 %121, 3
  %.not.i.i4.i = icmp sgt i32 %130, %105
  br i1 %.not.i.i4.i, label %sieve_sieve_loop.exit.i.i, label %tailrec.then.9.i.i.i

sieve_sieve_loop.exit.i.i:                        ; preds = %sieve_clear_multiples.exit.i.i.i, %sieve_find_next_prime.exit.i.i.i, %sieve_isqrt.exit.i.i
  br i1 %101, label %tailrec.then.9.lr.ph.i.i.i.i, label %sieve_run_sieve.exit.i

tailrec.then.9.lr.ph.i.i.i.i:                     ; preds = %sieve_sieve_loop.exit.i.i
  %wide.trip.count.i.i1.i.i = zext nneg i32 %87 to i64
  %xtraiter = and i64 %wide.trip.count.i.i1.i.i, 3
  %131 = add nsw i32 %87, -1
  %132 = icmp ult i32 %131, 3
  br i1 %132, label %tailrec.then.9.i.i2.i.i.epil.preheader, label %tailrec.then.9.lr.ph.i.i.i.i.new

tailrec.then.9.lr.ph.i.i.i.i.new:                 ; preds = %tailrec.then.9.lr.ph.i.i.i.i
  %unroll_iter = and i64 %wide.trip.count.i.i1.i.i, 16777212
  br label %tailrec.then.9.i.i2.i.i

tailrec.then.9.i.i2.i.i:                          ; preds = %tailrec.then.9.i.i2.i.i, %tailrec.then.9.lr.ph.i.i.i.i.new
  %indvars.iv.i.i.i.i = phi i64 [ 0, %tailrec.then.9.lr.ph.i.i.i.i.new ], [ %indvars.iv.next.i.i.i.i.3, %tailrec.then.9.i.i2.i.i ]
  %133 = phi i32 [ 0, %tailrec.then.9.lr.ph.i.i.i.i.new ], [ %139, %tailrec.then.9.i.i2.i.i ]
  %134 = phi i32 [ 0, %tailrec.then.9.lr.ph.i.i.i.i.new ], [ %141, %tailrec.then.9.i.i2.i.i ]
  %135 = phi i32 [ 0, %tailrec.then.9.lr.ph.i.i.i.i.new ], [ %143, %tailrec.then.9.i.i2.i.i ]
  %136 = phi i32 [ 1, %tailrec.then.9.lr.ph.i.i.i.i.new ], [ %137, %tailrec.then.9.i.i2.i.i ]
  %niter = phi i64 [ 0, %tailrec.then.9.lr.ph.i.i.i.i.new ], [ %niter.next.3, %tailrec.then.9.i.i2.i.i ]
  %slot.i.i.i3.i.i = getelementptr inbounds nuw [4 x i8], ptr %98, i64 %indvars.iv.i.i.i.i
  %old.i.i.i4.i.i = load i32, ptr %slot.i.i.i3.i.i, align 4
  %137 = add i32 %old.i.i.i4.i.i, %136
  %138 = getelementptr inbounds nuw [4 x i8], ptr %98, i64 %indvars.iv.i.i.i.i
  %slot.i.i.i3.i.i.1 = getelementptr inbounds nuw i8, ptr %138, i64 4
  %old.i.i.i4.i.i.1 = load i32, ptr %slot.i.i.i3.i.i.1, align 4
  %139 = add i32 %old.i.i.i4.i.i.1, %133
  %140 = getelementptr inbounds nuw [4 x i8], ptr %98, i64 %indvars.iv.i.i.i.i
  %slot.i.i.i3.i.i.2 = getelementptr inbounds nuw i8, ptr %140, i64 8
  %old.i.i.i4.i.i.2 = load i32, ptr %slot.i.i.i3.i.i.2, align 4
  %141 = add i32 %old.i.i.i4.i.i.2, %134
  %142 = getelementptr inbounds nuw [4 x i8], ptr %98, i64 %indvars.iv.i.i.i.i
  %slot.i.i.i3.i.i.3 = getelementptr inbounds nuw i8, ptr %142, i64 12
  %old.i.i.i4.i.i.3 = load i32, ptr %slot.i.i.i3.i.i.3, align 4
  %indvars.iv.next.i.i.i.i.3 = add nuw nsw i64 %indvars.iv.i.i.i.i, 4
  %143 = add i32 %old.i.i.i4.i.i.3, %135
  %niter.next.3 = add nuw i64 %niter, 4
  %niter.ncmp.3 = icmp eq i64 %niter.next.3, %unroll_iter
  br i1 %niter.ncmp.3, label %sieve_run_sieve.exit.i.loopexit.unr-lcssa, label %tailrec.then.9.i.i2.i.i

sieve_run_sieve.exit.i.loopexit.unr-lcssa:        ; preds = %tailrec.then.9.i.i2.i.i
  %bin.rdx = add i32 %139, %137
  %bin.rdx49 = add i32 %141, %bin.rdx
  %bin.rdx50 = add i32 %143, %bin.rdx49
  %lcmp.mod.not = icmp eq i64 %xtraiter, 0
  br i1 %lcmp.mod.not, label %sieve_run_sieve.exit.i, label %tailrec.then.9.i.i2.i.i.epil.preheader

tailrec.then.9.i.i2.i.i.epil.preheader:           ; preds = %sieve_run_sieve.exit.i.loopexit.unr-lcssa, %tailrec.then.9.lr.ph.i.i.i.i
  %indvars.iv.i.i.i.i.epil.init = phi i64 [ 0, %tailrec.then.9.lr.ph.i.i.i.i ], [ %indvars.iv.next.i.i.i.i.3, %sieve_run_sieve.exit.i.loopexit.unr-lcssa ]
  %.epil.init = phi i32 [ 1, %tailrec.then.9.lr.ph.i.i.i.i ], [ %bin.rdx50, %sieve_run_sieve.exit.i.loopexit.unr-lcssa ]
  %lcmp.mod48 = icmp ne i64 %xtraiter, 0
  tail call void @llvm.assume(i1 %lcmp.mod48)
  br label %tailrec.then.9.i.i2.i.i.epil

tailrec.then.9.i.i2.i.i.epil:                     ; preds = %tailrec.then.9.i.i2.i.i.epil, %tailrec.then.9.i.i2.i.i.epil.preheader
  %indvars.iv.i.i.i.i.epil = phi i64 [ %indvars.iv.i.i.i.i.epil.init, %tailrec.then.9.i.i2.i.i.epil.preheader ], [ %indvars.iv.next.i.i.i.i.epil, %tailrec.then.9.i.i2.i.i.epil ]
  %144 = phi i32 [ %.epil.init, %tailrec.then.9.i.i2.i.i.epil.preheader ], [ %145, %tailrec.then.9.i.i2.i.i.epil ]
  %epil.iter = phi i64 [ 0, %tailrec.then.9.i.i2.i.i.epil.preheader ], [ %epil.iter.next, %tailrec.then.9.i.i2.i.i.epil ]
  %slot.i.i.i3.i.i.epil = getelementptr inbounds nuw [4 x i8], ptr %98, i64 %indvars.iv.i.i.i.i.epil
  %old.i.i.i4.i.i.epil = load i32, ptr %slot.i.i.i3.i.i.epil, align 4
  %indvars.iv.next.i.i.i.i.epil = add nuw nsw i64 %indvars.iv.i.i.i.i.epil, 1
  %145 = add i32 %old.i.i.i4.i.i.epil, %144
  %epil.iter.next = add i64 %epil.iter, 1
  %epil.iter.cmp.not = icmp eq i64 %epil.iter.next, %xtraiter
  br i1 %epil.iter.cmp.not, label %sieve_run_sieve.exit.i, label %tailrec.then.9.i.i2.i.i.epil, !llvm.loop !28

sieve_run_sieve.exit.i:                           ; preds = %sieve_run_sieve.exit.i.loopexit.unr-lcssa, %tailrec.then.9.i.i2.i.i.epil, %sieve_sieve_loop.exit.i.i
  %.lcssa.i.i.i.i = phi i32 [ 1, %sieve_sieve_loop.exit.i.i ], [ %bin.rdx50, %sieve_run_sieve.exit.i.loopexit.unr-lcssa ], [ %145, %tailrec.then.9.i.i2.i.i.epil ]
  tail call void @free(ptr noundef %98)
  call void @llvm.lifetime.start.p0(ptr nonnull %3) #16
  call void @llvm.lifetime.start.p0(ptr nonnull %2) #16
  %146 = icmp slt i32 %.lcssa.i.i.i.i, 0
  br i1 %146, label %147, label %149

147:                                              ; preds = %sieve_run_sieve.exit.i
  store i8 45, ptr %3, align 1, !tbaa !23
  %148 = sub i32 0, %.lcssa.i.i.i.i
  br label %149

149:                                              ; preds = %147, %sieve_run_sieve.exit.i
  %150 = phi i64 [ 1, %147 ], [ 0, %sieve_run_sieve.exit.i ]
  %151 = phi i32 [ %148, %147 ], [ %.lcssa.i.i.i.i, %sieve_run_sieve.exit.i ]
  br label %152

152:                                              ; preds = %152, %149
  %153 = phi i32 [ %151, %149 ], [ %155, %152 ]
  %154 = phi i64 [ 0, %149 ], [ %160, %152 ]
  %155 = udiv i32 %153, 10
  %156 = mul i32 %155, 246
  %157 = add i32 %156, %153
  %158 = trunc i32 %157 to i8
  %159 = add i8 %158, 48
  %160 = add i64 %154, 1
  %161 = getelementptr inbounds nuw i8, ptr %2, i64 %154
  store i8 %159, ptr %161, align 1, !tbaa !23
  %162 = icmp ult i32 %153, 10
  br i1 %162, label %163, label %152, !llvm.loop !29

163:                                              ; preds = %152
  %164 = add i64 %160, %150
  %165 = icmp ugt i64 %164, 11
  br i1 %165, label %.loopexit.i.i.i, label %166

166:                                              ; preds = %163
  %167 = icmp eq i64 %160, 0
  br i1 %167, label %.loopexit.i.i.i, label %.preheader.i.i.i

.preheader.i.i.i:                                 ; preds = %166, %.preheader.i.i.i
  %168 = phi i64 [ %170, %.preheader.i.i.i ], [ %160, %166 ]
  %169 = phi i64 [ %173, %.preheader.i.i.i ], [ %150, %166 ]
  %170 = add i64 %168, -1
  %171 = getelementptr inbounds nuw i8, ptr %2, i64 %170
  %172 = load i8, ptr %171, align 1, !tbaa !23
  %173 = add i64 %169, 1
  %174 = getelementptr inbounds nuw i8, ptr %3, i64 %169
  store i8 %172, ptr %174, align 1, !tbaa !23
  %175 = icmp eq i64 %170, 0
  br i1 %175, label %.loopexit.i.i.i, label %.preheader.i.i.i, !llvm.loop !30

.loopexit.i.i.i:                                  ; preds = %.preheader.i.i.i, %166, %163
  %176 = phi i64 [ 0, %163 ], [ %150, %166 ], [ %173, %.preheader.i.i.i ]
  call void @llvm.lifetime.end.p0(ptr nonnull %2) #16
  %177 = add i64 %176, 1
  %178 = tail call ptr @malloc(i64 noundef %177) #15
  %179 = icmp eq ptr %178, null
  br i1 %179, label %180, label %sieve__anon_150.exit.i

180:                                              ; preds = %.loopexit.i.i.i
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

sieve__anon_150.exit.i:                           ; preds = %.loopexit.i.i.i
  call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %178, ptr noundef nonnull align 1 %3, i64 noundef %176, i1 noundef false) #16
  %181 = getelementptr inbounds nuw i8, ptr %178, i64 %176
  store i8 0, ptr %181, align 1, !tbaa !23
  call void @llvm.lifetime.end.p0(ptr nonnull %3) #16
  %sext.i = shl i64 %176, 32
  %182 = ashr exact i64 %sext.i, 32
  %183 = add nsw i64 %182, 14
  %184 = icmp ugt i64 %183, 2147483647
  br i1 %184, label %185, label %186

185:                                              ; preds = %sieve__anon_150.exit.i
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.32)
  unreachable

186:                                              ; preds = %sieve__anon_150.exit.i
  %187 = add nsw i64 %182, 15
  %188 = tail call ptr @malloc(i64 noundef %187) #15
  %189 = icmp eq ptr %188, null
  br i1 %189, label %190, label %sieve_op.plus_plus.2.exit.i

190:                                              ; preds = %186
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

sieve_op.plus_plus.2.exit.i:                      ; preds = %186
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 dereferenceable(14) %188, ptr noundef nonnull align 1 dereferenceable(14) @str.1, i64 noundef 14, i1 noundef false) #16
  %191 = getelementptr inbounds nuw i8, ptr %188, i64 14
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %191, ptr noundef nonnull align 1 %178, i64 noundef %182, i1 noundef false) #16
  %192 = getelementptr inbounds nuw i8, ptr %188, i64 %183
  store i8 0, ptr %192, align 1, !tbaa !23
  %193 = trunc nuw nsw i64 %183 to i32
  %.fca.0.insert.i.i.i = insertvalue %struct.Array poison, i32 %193, 0
  %.fca.1.insert.i.i.i = insertvalue %struct.Array %.fca.0.insert.i.i.i, ptr %188, 1
  tail call void @free(ptr noundef %178)
  tail call fastcc void @sieve__anon_149(%struct.Array %.fca.1.insert.i.i.i)
  tail call void @free(ptr noundef %188)
  br label %sieve_main.exit

sieve_main.exit:                                  ; preds = %then20.i, %sieve_op.plus_plus.2.exit.i
  %194 = phi i32 [ 1, %then20.i ], [ 0, %sieve_op.plus_plus.2.exit.i ]
  %195 = load ptr, ptr @stdout_buffer, align 8, !tbaa !10
  %196 = icmp eq ptr %195, null
  br i1 %196, label %197, label %209

197:                                              ; preds = %sieve_main.exit
  %198 = tail call dereferenceable_or_null(32) ptr @malloc(i64 noundef 32) #15
  %199 = icmp eq ptr %198, null
  br i1 %199, label %200, label %201

200:                                              ; preds = %197
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

201:                                              ; preds = %197
  store i64 8192, ptr %198, align 8, !tbaa !12
  %202 = getelementptr inbounds nuw i8, ptr %198, i64 8
  store i64 0, ptr %202, align 8, !tbaa !16
  %203 = getelementptr inbounds nuw i8, ptr %198, i64 24
  store i32 1, ptr %203, align 8, !tbaa !17
  %204 = tail call dereferenceable_or_null(8192) ptr @malloc(i64 noundef 8192) #15
  %205 = getelementptr inbounds nuw i8, ptr %198, i64 16
  store ptr %204, ptr %205, align 8, !tbaa !18
  %206 = icmp eq ptr %204, null
  br i1 %206, label %207, label %208

207:                                              ; preds = %201
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

208:                                              ; preds = %201
  store ptr %198, ptr @stdout_buffer, align 8, !tbaa !10
  br label %209

209:                                              ; preds = %208, %sieve_main.exit
  %210 = load ptr, ptr @stdout_buffer, align 8, !tbaa !10
  %211 = icmp eq ptr %210, null
  br i1 %211, label %mml_sys_flush.exit, label %212

212:                                              ; preds = %209
  %213 = getelementptr inbounds nuw i8, ptr %210, i64 16
  %214 = load ptr, ptr %213, align 8, !tbaa !18
  %215 = icmp eq ptr %214, null
  br i1 %215, label %mml_sys_flush.exit, label %216

216:                                              ; preds = %212
  %217 = getelementptr inbounds nuw i8, ptr %210, i64 8
  %218 = load i64, ptr %217, align 8, !tbaa !16
  %219 = icmp eq i64 %218, 0
  br i1 %219, label %mml_sys_flush.exit, label %220

220:                                              ; preds = %216
  %221 = getelementptr inbounds nuw i8, ptr %210, i64 24
  %222 = load i32, ptr %221, align 8, !tbaa !17
  %223 = tail call i64 @"\01_write"(i32 noundef %222, ptr noundef nonnull %214, i64 noundef %218) #16
  store i64 0, ptr %217, align 8, !tbaa !16
  br label %mml_sys_flush.exit

mml_sys_flush.exit:                               ; preds = %209, %212, %216, %220
  br i1 %6, label %done.i, label %visit.preheader.i

visit.preheader.i:                                ; preds = %mml_sys_flush.exit
  %wide.trip.count.i = zext nneg i32 %5 to i64
  br label %visit.i

visit.i:                                          ; preds = %sieve__anon_151.exit.i, %visit.preheader.i
  %indvars.iv.i = phi i64 [ 0, %visit.preheader.i ], [ %indvars.iv.next.i, %sieve__anon_151.exit.i ]
  %slot.i = getelementptr inbounds nuw [16 x i8], ptr %14, i64 %indvars.iv.i
  %224 = getelementptr inbounds nuw i8, ptr %slot.i, i64 8
  %.fca.1.extract.i.i1 = load ptr, ptr %224, align 8
  %225 = icmp eq ptr %.fca.1.extract.i.i1, null
  br i1 %225, label %sieve__anon_151.exit.i, label %226

226:                                              ; preds = %visit.i
  tail call void @free(ptr noundef %.fca.1.extract.i.i1)
  br label %sieve__anon_151.exit.i

sieve__anon_151.exit.i:                           ; preds = %226, %visit.i
  %indvars.iv.next.i = add nuw nsw i64 %indvars.iv.i, 1
  %exitcond.not.i = icmp eq i64 %indvars.iv.next.i, %wide.trip.count.i
  br i1 %exitcond.not.i, label %done.i, label %visit.i

done.i:                                           ; preds = %sieve__anon_151.exit.i, %mml_sys_flush.exit
  %227 = icmp eq ptr %14, null
  br i1 %227, label %sieve___free_Array_AN23_007300740064006c00690062003a003a0074007900700065006400650066003a003a0053007400720069006e0067.exit, label %228

228:                                              ; preds = %done.i
  tail call void @free(ptr noundef %14)
  br label %sieve___free_Array_AN23_007300740064006c00690062003a003a0074007900700065006400650066003a003a0053007400720069006e0067.exit

sieve___free_Array_AN23_007300740064006c00690062003a003a0074007900700065006400650066003a003a0053007400720069006e0067.exit: ; preds = %done.i, %228
  ret i32 %194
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

declare i64 @"\01_writev"(i32 noundef, ptr noundef, i32 noundef) local_unnamed_addr #4

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.smax.i32(i32, i32) #7

; Function Attrs: nofree noreturn
declare void @exit(i32 noundef) local_unnamed_addr #10

; Function Attrs: cold nofree noinline noreturn nounwind optsize ssp uwtable(sync)
define internal fastcc void @array_index_fail() unnamed_addr #11 {
  %1 = load ptr, ptr @__stderrp, align 8, !tbaa !31
  %2 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %1, ptr noundef nonnull @.str.33, i32 noundef 0, i32 noundef 0) #16
  %3 = load ptr, ptr @__stderrp, align 8, !tbaa !31
  %4 = tail call i32 @fflush(ptr noundef %3)
  tail call void @exit(i32 noundef 1) #18
  unreachable
}

; Function Attrs: nofree nounwind
declare noundef i32 @fprintf(ptr noundef captures(none), ptr noundef readonly captures(none), ...) local_unnamed_addr #12

; Function Attrs: nofree nounwind
declare noundef i32 @fflush(ptr noundef captures(none)) local_unnamed_addr #12

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #13

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.experimental.memset.pattern.p0.i32.i64(ptr writeonly captures(none), i32, i64, i1 immarg) #13

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: write)
declare void @llvm.assume(i1 noundef) #14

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
attributes #13 = { nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #14 = { nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: write) }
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
!12 = !{!13, !14, i64 0}
!13 = !{!"", !14, i64 0, !14, i64 8, !15, i64 16, !3, i64 24}
!14 = !{!"long", !4, i64 0}
!15 = !{!"p1 omnipotent char", !11, i64 0}
!16 = !{!13, !14, i64 8}
!17 = !{!13, !3, i64 24}
!18 = !{!13, !15, i64 16}
!19 = !{!20, !11, i64 0}
!20 = !{!"iovec", !11, i64 0, !14, i64 8}
!21 = !{!20, !14, i64 8}
!22 = !{!15, !15, i64 0}
!23 = !{!4, !4, i64 0}
!24 = distinct !{!24, !25, !26}
!25 = !{!"llvm.loop.mustprogress"}
!26 = !{!"llvm.loop.unroll.disable"}
!27 = distinct !{!27, !25, !26}
!28 = distinct !{!28, !26}
!29 = distinct !{!29, !25, !26}
!30 = distinct !{!30, !25, !26}
!31 = !{!32, !32, i64 0}
!32 = !{!"p1 _ZTS7__sFILE", !11, i64 0}
