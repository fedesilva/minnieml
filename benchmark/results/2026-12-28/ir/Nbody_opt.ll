; ModuleID = 'Nbody_opt.bc'
source_filename = "llvm-link"
target datalayout = "e-m:o-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-n32:64-S128-Fn32"
target triple = "arm64-apple-macosx26.0.0"

%struct.Array = type { i32, ptr }

@llvm.global_ctors = appending global [0 x { i32, ptr, ptr }] zeroinitializer
@str.0 = private constant [42 x i8] c"Usage: nbody <nonnegative iteration count>", align 1
@.str.1 = private unnamed_addr constant [2 x i8] c"\0A\00", align 1
@.str.10 = private unnamed_addr constant [5 x i8] c"%.*f\00", align 1
@.str.11 = private unnamed_addr constant [32 x i8] c"to_str_fixed: formatting failed\00", align 1
@.str.18 = private unnamed_addr constant [25 x i8] c"str_to_int: empty string\00", align 1
@.str.19 = private unnamed_addr constant [33 x i8] c"str_to_int: no digits after sign\00", align 1
@.str.20 = private unnamed_addr constant [32 x i8] c"str_to_int: non-digit character\00", align 1
@.str.21 = private unnamed_addr constant [33 x i8] c"str_to_int: integer out of range\00", align 1
@.str.30 = private unnamed_addr constant [8 x i8] c"panic: \00", align 1
@.str.31 = private unnamed_addr constant [14 x i8] c"out of memory\00", align 1
@stdout_buffer = internal unnamed_addr global ptr null, align 8
@.str.32 = private unnamed_addr constant [27 x i8] c"length exceeds Int32 range\00", align 1

; Function Attrs: inlinehint nounwind
define internal fastcc void @nbody__anon_145(%struct.Array %0) unnamed_addr #0 {
entry:
  %.fca.0.extract = extractvalue %struct.Array %0, 0
  %.fca.1.extract = extractvalue %struct.Array %0, 1
  %1 = load ptr, ptr @stdout_buffer, align 8, !tbaa !10
  %2 = icmp eq ptr %1, null
  br i1 %2, label %3, label %14

3:                                                ; preds = %entry
  %4 = tail call dereferenceable_or_null(32) ptr @malloc(i64 noundef 32) #13
  %5 = icmp eq ptr %4, null
  br i1 %5, label %6, label %7

6:                                                ; preds = %3
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

7:                                                ; preds = %3
  store <2 x i64> <i64 8192, i64 0>, ptr %4, align 8, !tbaa !12
  %8 = getelementptr inbounds nuw i8, ptr %4, i64 24
  store i32 1, ptr %8, align 8, !tbaa !14
  %9 = tail call dereferenceable_or_null(8192) ptr @malloc(i64 noundef 8192) #13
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
  %41 = tail call i64 @"\01_write"(i32 noundef %40, ptr noundef nonnull %34, i64 noundef %29) #14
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
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef align 1 %50, ptr noundef align 1 %31, i64 noundef %49, i1 noundef false) #14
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
  %76 = tail call i64 @"\01_write"(i32 noundef %75, ptr noundef nonnull %65, i64 noundef %61) #14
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
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef align 1 %85, ptr noundef align 1 %62, i64 noundef %84, i1 noundef false) #14
  %86 = load i64, ptr %57, align 8, !tbaa !18
  %87 = add i64 %86, %84
  store i64 %87, ptr %57, align 8, !tbaa !18
  %88 = getelementptr inbounds nuw i8, ptr %62, i64 %84
  %89 = icmp eq i64 %84, 0
  br i1 %89, label %60, label %println.exit

println.exit:                                     ; preds = %81, %.thread.i
  ret void
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(read, inaccessiblemem: none, target_mem: none)
define internal fastcc double @nbody_energy(%struct.Array %0) unnamed_addr #1 {
nbody_pair_energy.exit.4:
  %source.i = extractvalue %struct.Array %0, 1
  %slot.i2.i = getelementptr inbounds nuw i8, ptr %source.i, i64 56
  %old.elt3.i6.i = getelementptr inbounds nuw i8, ptr %source.i, i64 72
  %old.unpack4.i7.i = load double, ptr %old.elt3.i6.i, align 8
  %old.elt11.i14.i = getelementptr inbounds nuw i8, ptr %source.i, i64 104
  %old.unpack12.i15.i = load double, ptr %old.elt11.i14.i, align 8
  %slot.i2.i.1 = getelementptr inbounds nuw i8, ptr %source.i, i64 112
  %old.elt3.i6.i.1 = getelementptr inbounds nuw i8, ptr %source.i, i64 128
  %old.unpack4.i7.i.1 = load double, ptr %old.elt3.i6.i.1, align 8
  %old.elt11.i14.i.1 = getelementptr inbounds nuw i8, ptr %source.i, i64 160
  %old.unpack12.i15.i.1 = load double, ptr %old.elt11.i14.i.1, align 8
  %slot.i2.i.2 = getelementptr inbounds nuw i8, ptr %source.i, i64 168
  %old.elt3.i6.i.2 = getelementptr inbounds nuw i8, ptr %source.i, i64 184
  %old.unpack4.i7.i.2 = load double, ptr %old.elt3.i6.i.2, align 8
  %old.elt11.i14.i.2 = getelementptr inbounds nuw i8, ptr %source.i, i64 216
  %old.unpack12.i15.i.2 = load double, ptr %old.elt11.i14.i.2, align 8
  %old.elt11.i = getelementptr inbounds nuw i8, ptr %source.i, i64 48
  %old.unpack12.i = load double, ptr %old.elt11.i, align 8
  %1 = fmul double %old.unpack12.i, 5.000000e-01
  %old.elt5.i = getelementptr inbounds nuw i8, ptr %source.i, i64 24
  %old.unpack6.i = load double, ptr %old.elt5.i, align 8
  %2 = fmul double %old.unpack6.i, %old.unpack6.i
  %old.elt7.i = getelementptr inbounds nuw i8, ptr %source.i, i64 32
  %old.unpack8.i = load double, ptr %old.elt7.i, align 8
  %3 = fmul double %old.unpack8.i, %old.unpack8.i
  %4 = fadd double %2, %3
  %old.elt9.i = getelementptr inbounds nuw i8, ptr %source.i, i64 40
  %old.unpack10.i = load double, ptr %old.elt9.i, align 8
  %5 = fmul double %old.unpack10.i, %old.unpack10.i
  %6 = fadd double %4, %5
  %7 = fmul double %1, %6
  %8 = fadd double %7, 0.000000e+00
  %9 = fmul double %old.unpack12.i, %old.unpack12.i15.i
  %old.unpack.i = load double, ptr %source.i, align 8
  %old.elt1.i = getelementptr inbounds nuw i8, ptr %source.i, i64 8
  %old.unpack2.i = load double, ptr %old.elt1.i, align 8
  %old.elt3.i = getelementptr inbounds nuw i8, ptr %source.i, i64 16
  %old.unpack4.i = load double, ptr %old.elt3.i, align 8
  %10 = fsub double %old.unpack4.i, %old.unpack4.i7.i
  %11 = fmul double %10, %10
  %old.elt11.i14.i.19 = getelementptr inbounds nuw i8, ptr %source.i, i64 160
  %old.unpack12.i15.i.110 = load double, ptr %old.elt11.i14.i.19, align 8
  %12 = fmul double %old.unpack12.i, %old.unpack12.i15.i.110
  %slot.i2.i.13 = getelementptr inbounds nuw i8, ptr %source.i, i64 112
  %old.unpack.i3.i.14 = load double, ptr %slot.i2.i.13, align 8
  %13 = fsub double %old.unpack.i, %old.unpack.i3.i.14
  %14 = fmul double %13, %13
  %old.elt1.i4.i.15 = getelementptr inbounds nuw i8, ptr %source.i, i64 120
  %old.unpack2.i5.i.16 = load double, ptr %old.elt1.i4.i.15, align 8
  %15 = fsub double %old.unpack2.i, %old.unpack2.i5.i.16
  %16 = fmul double %15, %15
  %17 = fadd double %14, %16
  %old.elt3.i6.i.17 = getelementptr inbounds nuw i8, ptr %source.i, i64 128
  %old.unpack4.i7.i.18 = load double, ptr %old.elt3.i6.i.17, align 8
  %18 = fsub double %old.unpack4.i, %old.unpack4.i7.i.18
  %19 = fmul double %18, %18
  %20 = fadd double %17, %19
  %21 = tail call double @llvm.sqrt.f64(double %20)
  %22 = fdiv double %12, %21
  %old.elt11.i14.i.218 = getelementptr inbounds nuw i8, ptr %source.i, i64 216
  %old.unpack12.i15.i.219 = load double, ptr %old.elt11.i14.i.218, align 8
  %23 = fmul double %old.unpack12.i, %old.unpack12.i15.i.219
  %slot.i2.i.212 = getelementptr inbounds nuw i8, ptr %source.i, i64 168
  %old.unpack.i3.i.213 = load double, ptr %slot.i2.i.212, align 8
  %24 = fsub double %old.unpack.i, %old.unpack.i3.i.213
  %25 = fmul double %24, %24
  %old.elt1.i4.i.214 = getelementptr inbounds nuw i8, ptr %source.i, i64 176
  %old.unpack2.i5.i.215 = load double, ptr %old.elt1.i4.i.214, align 8
  %26 = fsub double %old.unpack2.i, %old.unpack2.i5.i.215
  %27 = fmul double %26, %26
  %28 = fadd double %25, %27
  %old.elt3.i6.i.216 = getelementptr inbounds nuw i8, ptr %source.i, i64 184
  %old.unpack4.i7.i.217 = load double, ptr %old.elt3.i6.i.216, align 8
  %29 = fsub double %old.unpack4.i, %old.unpack4.i7.i.217
  %30 = fmul double %29, %29
  %31 = fadd double %28, %30
  %32 = tail call double @llvm.sqrt.f64(double %31)
  %33 = fdiv double %23, %32
  %old.elt11.i14.i.327 = getelementptr inbounds nuw i8, ptr %source.i, i64 272
  %old.unpack12.i15.i.328 = load double, ptr %old.elt11.i14.i.327, align 8
  %34 = fmul double %old.unpack12.i, %old.unpack12.i15.i.328
  %slot.i2.i.321 = getelementptr inbounds nuw i8, ptr %source.i, i64 224
  %old.unpack.i3.i.322 = load double, ptr %slot.i2.i.321, align 8
  %35 = fsub double %old.unpack.i, %old.unpack.i3.i.322
  %36 = fmul double %35, %35
  %old.elt1.i4.i.323 = getelementptr inbounds nuw i8, ptr %source.i, i64 232
  %old.unpack2.i5.i.324 = load double, ptr %old.elt1.i4.i.323, align 8
  %37 = fsub double %old.unpack2.i, %old.unpack2.i5.i.324
  %38 = fmul double %37, %37
  %39 = fadd double %36, %38
  %old.elt3.i6.i.325 = getelementptr inbounds nuw i8, ptr %source.i, i64 240
  %old.unpack4.i7.i.326 = load double, ptr %old.elt3.i6.i.325, align 8
  %40 = fsub double %old.unpack4.i, %old.unpack4.i7.i.326
  %41 = fmul double %40, %40
  %42 = fadd double %39, %41
  %43 = tail call double @llvm.sqrt.f64(double %42)
  %44 = fdiv double %34, %43
  %45 = fmul double %old.unpack12.i15.i, 5.000000e-01
  %old.elt5.i.1 = getelementptr inbounds nuw i8, ptr %source.i, i64 80
  %old.unpack6.i.1 = load double, ptr %old.elt5.i.1, align 8
  %46 = fmul double %old.unpack6.i.1, %old.unpack6.i.1
  %old.elt7.i.1 = getelementptr inbounds nuw i8, ptr %source.i, i64 88
  %47 = load <2 x double>, ptr %old.elt7.i.1, align 8
  %48 = fmul <2 x double> %47, %47
  %49 = extractelement <2 x double> %48, i64 0
  %50 = fadd double %46, %49
  %51 = extractelement <2 x double> %48, i64 1
  %52 = fadd double %50, %51
  %53 = fmul double %45, %52
  %54 = fmul double %old.unpack12.i15.i, %old.unpack12.i15.i.1
  %55 = fsub double %old.unpack4.i7.i, %old.unpack4.i7.i.1
  %56 = fmul double %55, %55
  %old.elt11.i14.i.1.1 = getelementptr inbounds nuw i8, ptr %source.i, i64 216
  %old.unpack12.i15.i.1.1 = load double, ptr %old.elt11.i14.i.1.1, align 8
  %57 = fmul double %old.unpack12.i15.i, %old.unpack12.i15.i.1.1
  %slot.i2.i.1.1 = getelementptr inbounds nuw i8, ptr %source.i, i64 168
  %old.elt3.i6.i.1.1 = getelementptr inbounds nuw i8, ptr %source.i, i64 184
  %old.unpack4.i7.i.1.1 = load double, ptr %old.elt3.i6.i.1.1, align 8
  %58 = fsub double %old.unpack4.i7.i, %old.unpack4.i7.i.1.1
  %59 = fmul double %58, %58
  %old.elt11.i14.i.1.2 = getelementptr inbounds nuw i8, ptr %source.i, i64 272
  %old.unpack12.i15.i.1.2 = load double, ptr %old.elt11.i14.i.1.2, align 8
  %60 = fmul double %old.unpack12.i15.i, %old.unpack12.i15.i.1.2
  %slot.i2.i.1.2 = getelementptr inbounds nuw i8, ptr %source.i, i64 224
  %61 = load <2 x double>, ptr %slot.i2.i, align 8
  %62 = extractelement <2 x double> %61, i64 0
  %63 = fsub double %old.unpack.i, %62
  %64 = fmul double %63, %63
  %65 = extractelement <2 x double> %61, i64 1
  %66 = fsub double %old.unpack2.i, %65
  %67 = fmul double %66, %66
  %68 = fadd double %64, %67
  %69 = fadd double %68, %11
  %70 = tail call double @llvm.sqrt.f64(double %69)
  %71 = fdiv double %9, %70
  %72 = fsub double %8, %71
  %73 = fsub double %72, %22
  %74 = fsub double %73, %33
  %75 = fsub double %74, %44
  %76 = fadd double %75, %53
  %77 = load <2 x double>, ptr %slot.i2.i.1.1, align 8
  %78 = fsub <2 x double> %61, %77
  %79 = fmul <2 x double> %78, %78
  %shift = shufflevector <2 x double> %79, <2 x double> poison, <2 x i32> <i32 1, i32 poison>
  %foldExtExtBinop = fadd <2 x double> %79, %shift
  %80 = extractelement <2 x double> %foldExtExtBinop, i64 0
  %81 = fadd double %80, %59
  %82 = tail call double @llvm.sqrt.f64(double %81)
  %83 = fdiv double %57, %82
  %84 = load <2 x double>, ptr %slot.i2.i.1.2, align 8
  %85 = fsub <2 x double> %61, %84
  %86 = fmul <2 x double> %85, %85
  %shift2 = shufflevector <2 x double> %86, <2 x double> poison, <2 x i32> <i32 1, i32 poison>
  %foldExtExtBinop3 = fadd <2 x double> %86, %shift2
  %87 = extractelement <2 x double> %foldExtExtBinop3, i64 0
  %old.elt3.i6.i.1.2 = getelementptr inbounds nuw i8, ptr %source.i, i64 240
  %old.unpack4.i7.i.1.2 = load double, ptr %old.elt3.i6.i.1.2, align 8
  %88 = fsub double %old.unpack4.i7.i, %old.unpack4.i7.i.1.2
  %89 = fmul double %88, %88
  %90 = fadd double %87, %89
  %91 = tail call double @llvm.sqrt.f64(double %90)
  %92 = fdiv double %60, %91
  %93 = fmul double %old.unpack12.i15.i.1, 5.000000e-01
  %old.elt5.i.2 = getelementptr inbounds nuw i8, ptr %source.i, i64 136
  %old.unpack6.i.2 = load double, ptr %old.elt5.i.2, align 8
  %94 = fmul double %old.unpack6.i.2, %old.unpack6.i.2
  %old.elt7.i.2 = getelementptr inbounds nuw i8, ptr %source.i, i64 144
  %95 = load <2 x double>, ptr %old.elt7.i.2, align 8
  %96 = fmul <2 x double> %95, %95
  %97 = extractelement <2 x double> %96, i64 0
  %98 = fadd double %94, %97
  %99 = extractelement <2 x double> %96, i64 1
  %100 = fadd double %98, %99
  %101 = fmul double %93, %100
  %102 = fmul double %old.unpack12.i15.i.1, %old.unpack12.i15.i.2
  %103 = fsub double %old.unpack4.i7.i.1, %old.unpack4.i7.i.2
  %104 = fmul double %103, %103
  %old.elt11.i14.i.2.1 = getelementptr inbounds nuw i8, ptr %source.i, i64 272
  %old.unpack12.i15.i.2.1 = load double, ptr %old.elt11.i14.i.2.1, align 8
  %105 = fmul double %old.unpack12.i15.i.1, %old.unpack12.i15.i.2.1
  %slot.i2.i.2.1 = getelementptr inbounds nuw i8, ptr %source.i, i64 224
  %106 = load <2 x double>, ptr %slot.i2.i.1, align 8
  %foldExtExtBinop5 = fsub <2 x double> %61, %106
  %foldExtExtBinop7 = fmul <2 x double> %foldExtExtBinop5, %foldExtExtBinop5
  %foldExtExtBinop9 = fsub <2 x double> %61, %106
  %foldExtExtBinop11 = fmul <2 x double> %foldExtExtBinop9, %foldExtExtBinop9
  %shift13 = shufflevector <2 x double> %foldExtExtBinop11, <2 x double> poison, <2 x i32> <i32 1, i32 poison>
  %foldExtExtBinop14 = fadd <2 x double> %foldExtExtBinop7, %shift13
  %107 = extractelement <2 x double> %foldExtExtBinop14, i64 0
  %108 = fadd double %107, %56
  %109 = tail call double @llvm.sqrt.f64(double %108)
  %110 = fdiv double %54, %109
  %111 = fsub double %76, %110
  %112 = fsub double %111, %83
  %113 = fsub double %112, %92
  %114 = fadd double %113, %101
  %115 = load <2 x double>, ptr %slot.i2.i.2.1, align 8
  %116 = fsub <2 x double> %106, %115
  %117 = fmul <2 x double> %116, %116
  %shift16 = shufflevector <2 x double> %117, <2 x double> poison, <2 x i32> <i32 1, i32 poison>
  %foldExtExtBinop17 = fadd <2 x double> %117, %shift16
  %118 = extractelement <2 x double> %foldExtExtBinop17, i64 0
  %old.elt3.i6.i.2.1 = getelementptr inbounds nuw i8, ptr %source.i, i64 240
  %old.unpack4.i7.i.2.1 = load double, ptr %old.elt3.i6.i.2.1, align 8
  %119 = fsub double %old.unpack4.i7.i.1, %old.unpack4.i7.i.2.1
  %120 = fmul double %119, %119
  %121 = fadd double %118, %120
  %122 = tail call double @llvm.sqrt.f64(double %121)
  %123 = fdiv double %105, %122
  %124 = fmul double %old.unpack12.i15.i.2, 5.000000e-01
  %old.elt5.i.3 = getelementptr inbounds nuw i8, ptr %source.i, i64 192
  %old.unpack6.i.3 = load double, ptr %old.elt5.i.3, align 8
  %125 = fmul double %old.unpack6.i.3, %old.unpack6.i.3
  %old.elt7.i.3 = getelementptr inbounds nuw i8, ptr %source.i, i64 200
  %126 = load <2 x double>, ptr %old.elt7.i.3, align 8
  %127 = fmul <2 x double> %126, %126
  %128 = extractelement <2 x double> %127, i64 0
  %129 = fadd double %125, %128
  %130 = extractelement <2 x double> %127, i64 1
  %131 = fadd double %129, %130
  %132 = fmul double %124, %131
  %old.elt11.i14.i.3 = getelementptr inbounds nuw i8, ptr %source.i, i64 272
  %old.unpack12.i15.i.3 = load double, ptr %old.elt11.i14.i.3, align 8
  %133 = fmul double %old.unpack12.i15.i.2, %old.unpack12.i15.i.3
  %slot.i2.i.3 = getelementptr inbounds nuw i8, ptr %source.i, i64 224
  %134 = load <2 x double>, ptr %slot.i2.i.2, align 8
  %135 = fsub <2 x double> %106, %134
  %136 = fmul <2 x double> %135, %135
  %shift19 = shufflevector <2 x double> %136, <2 x double> poison, <2 x i32> <i32 1, i32 poison>
  %foldExtExtBinop20 = fadd <2 x double> %136, %shift19
  %137 = extractelement <2 x double> %foldExtExtBinop20, i64 0
  %138 = fadd double %137, %104
  %139 = tail call double @llvm.sqrt.f64(double %138)
  %140 = fdiv double %102, %139
  %141 = fsub double %114, %140
  %142 = fsub double %141, %123
  %143 = fadd double %142, %132
  %144 = load <2 x double>, ptr %slot.i2.i.3, align 8
  %145 = fsub <2 x double> %134, %144
  %146 = fmul <2 x double> %145, %145
  %shift22 = shufflevector <2 x double> %146, <2 x double> poison, <2 x i32> <i32 1, i32 poison>
  %foldExtExtBinop23 = fadd <2 x double> %146, %shift22
  %147 = extractelement <2 x double> %foldExtExtBinop23, i64 0
  %old.elt3.i6.i.3 = getelementptr inbounds nuw i8, ptr %source.i, i64 240
  %old.unpack4.i7.i.3 = load double, ptr %old.elt3.i6.i.3, align 8
  %148 = fsub double %old.unpack4.i7.i.2, %old.unpack4.i7.i.3
  %149 = fmul double %148, %148
  %150 = fadd double %147, %149
  %151 = tail call double @llvm.sqrt.f64(double %150)
  %152 = fdiv double %133, %151
  %153 = fsub double %143, %152
  %154 = fmul double %old.unpack12.i15.i.3, 5.000000e-01
  %old.elt5.i.4 = getelementptr inbounds nuw i8, ptr %source.i, i64 248
  %old.unpack6.i.4 = load double, ptr %old.elt5.i.4, align 8
  %155 = fmul double %old.unpack6.i.4, %old.unpack6.i.4
  %old.elt7.i.4 = getelementptr inbounds nuw i8, ptr %source.i, i64 256
  %156 = load <2 x double>, ptr %old.elt7.i.4, align 8
  %157 = fmul <2 x double> %156, %156
  %158 = extractelement <2 x double> %157, i64 0
  %159 = fadd double %155, %158
  %160 = extractelement <2 x double> %157, i64 1
  %161 = fadd double %159, %160
  %162 = fmul double %154, %161
  %163 = fadd double %153, %162
  ret double %163
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.sqrt.f64(double) #2

; Function Attrs: nounwind
define range(i32 0, 2) i32 @main(i32 %0, ptr nofree readonly captures(none) %1) local_unnamed_addr #3 {
entry:
  %2 = tail call i32 @llvm.smax.i32(i32 %0, i32 1)
  %3 = add nsw i32 %2, -1
  %4 = icmp eq i32 %3, 0
  br i1 %4, label %._crit_edge.i.i, label %5

5:                                                ; preds = %entry
  %6 = zext nneg i32 %3 to i64
  %7 = shl nuw nsw i64 %6, 4
  %8 = tail call ptr @malloc(i64 noundef %7) #13
  %9 = icmp eq ptr %8, null
  br i1 %9, label %10, label %._crit_edge.i.i

10:                                               ; preds = %5
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

._crit_edge.i.i:                                  ; preds = %5, %entry
  %.pre-phi.i.i = phi i64 [ %6, %5 ], [ 0, %entry ]
  %11 = phi ptr [ %8, %5 ], [ null, %entry ]
  %12 = icmp sgt i32 %0, 1
  br i1 %12, label %.preheader.i.i, label %nbody__anon_149.exit

.preheader.i.i:                                   ; preds = %._crit_edge.i.i, %31
  %13 = phi i64 [ %14, %31 ], [ 0, %._crit_edge.i.i ]
  %14 = add nuw nsw i64 %13, 1
  %15 = getelementptr inbounds nuw [8 x i8], ptr %1, i64 %14
  %16 = load ptr, ptr %15, align 8, !tbaa !20
  %17 = tail call i64 @strlen(ptr noundef nonnull dereferenceable(1) %16) #14
  %18 = icmp ugt i64 %17, 2147483647
  br i1 %18, label %19, label %20

19:                                               ; preds = %.preheader.i.i
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.32)
  unreachable

20:                                               ; preds = %.preheader.i.i
  %21 = getelementptr inbounds nuw [16 x i8], ptr %11, i64 %13
  %22 = icmp eq i64 %17, 0
  br i1 %22, label %31, label %23

23:                                               ; preds = %20
  %24 = add nuw nsw i64 %17, 1
  %25 = tail call ptr @malloc(i64 noundef %24) #13
  %26 = icmp eq ptr %25, null
  br i1 %26, label %27, label %28

27:                                               ; preds = %23
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

28:                                               ; preds = %23
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %25, ptr noundef nonnull align 1 %16, i64 noundef %17, i1 noundef false) #14
  %29 = getelementptr inbounds nuw i8, ptr %25, i64 %17
  store i8 0, ptr %29, align 1, !tbaa !21
  %30 = ptrtoint ptr %25 to i64
  br label %31

31:                                               ; preds = %28, %20
  %32 = phi i64 [ %30, %28 ], [ 0, %20 ]
  store i64 %17, ptr %21, align 8
  %33 = getelementptr inbounds nuw i8, ptr %21, i64 8
  store i64 %32, ptr %33, align 8, !tbaa !20
  %34 = icmp eq i64 %14, %.pre-phi.i.i
  br i1 %34, label %nbody__anon_149.exit, label %.preheader.i.i, !llvm.loop !22

nbody__anon_149.exit:                             ; preds = %31, %._crit_edge.i.i
  %35 = icmp eq i64 %.pre-phi.i.i, 1
  br i1 %35, label %nbody_array_get__instance_27.exit.i, label %then11.i

nbody_array_get__instance_27.exit.i:              ; preds = %nbody__anon_149.exit
  %old.i.i = load %struct.Array, ptr %11, align 8
  %.fca.0.extract.i.i = extractvalue %struct.Array %old.i.i, 0
  %.fca.1.extract.i.i = extractvalue %struct.Array %old.i.i, 1
  %.sroa.0.0.insert.ext.i.i = zext i32 %.fca.0.extract.i.i to i64
  %36 = icmp eq ptr %.fca.1.extract.i.i, null
  %37 = icmp eq i32 %.fca.0.extract.i.i, 0
  %38 = select i1 %36, i1 true, i1 %37
  br i1 %38, label %39, label %40

39:                                               ; preds = %nbody_array_get__instance_27.exit.i
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.18)
  unreachable

40:                                               ; preds = %nbody_array_get__instance_27.exit.i
  %41 = load i8, ptr %.fca.1.extract.i.i, align 1, !tbaa !21
  switch i8 %41, label %45 [
    i8 45, label %42
    i8 43, label %42
  ]

42:                                               ; preds = %40, %40
  %43 = icmp eq i8 %41, 45
  %44 = select i1 %43, i32 -1, i32 1
  br label %45

45:                                               ; preds = %42, %40
  %46 = phi i32 [ %44, %42 ], [ 1, %40 ]
  %47 = phi i32 [ 1, %42 ], [ 0, %40 ]
  %48 = icmp slt i32 %47, %.fca.0.extract.i.i
  br i1 %48, label %50, label %49

49:                                               ; preds = %45
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.19)
  unreachable

50:                                               ; preds = %45
  %51 = icmp slt i32 %46, 0
  %52 = select i1 %51, i64 2147483648, i64 2147483647
  %53 = zext nneg i32 %47 to i64
  br label %54

54:                                               ; preds = %71, %50
  %55 = phi i64 [ %53, %50 ], [ %74, %71 ]
  %56 = phi i64 [ 0, %50 ], [ %73, %71 ]
  %57 = getelementptr inbounds nuw i8, ptr %.fca.1.extract.i.i, i64 %55
  %58 = load i8, ptr %57, align 1, !tbaa !21
  %59 = add i8 %58, -58
  %60 = icmp ult i8 %59, -10
  br i1 %60, label %61, label %62

61:                                               ; preds = %54
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.20)
  unreachable

62:                                               ; preds = %54
  %63 = add nsw i8 %58, -48
  %64 = zext nneg i8 %63 to i64
  %65 = sub nuw nsw i64 %52, %64
  %66 = trunc nuw i64 %65 to i32
  %67 = udiv i32 %66, 10
  %68 = zext nneg i32 %67 to i64
  %69 = icmp sgt i64 %56, %68
  br i1 %69, label %70, label %71

70:                                               ; preds = %62
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.21)
  unreachable

71:                                               ; preds = %62
  %72 = mul nsw i64 %56, 10
  %73 = add nsw i64 %72, %64
  %74 = add nuw nsw i64 %55, 1
  %75 = icmp eq i64 %74, %.sroa.0.0.insert.ext.i.i
  br i1 %75, label %merge5.i, label %54, !llvm.loop !24

merge5.i:                                         ; preds = %71
  %76 = trunc i64 %73 to i32
  %77 = mul i32 %46, %76
  %78 = icmp slt i32 %77, 0
  br i1 %78, label %then11.i, label %else12.i

then11.i:                                         ; preds = %merge5.i, %nbody__anon_149.exit
  tail call fastcc void @nbody__anon_145(%struct.Array { i32 42, ptr @str.0 })
  br label %nbody_main.exit

else12.i:                                         ; preds = %merge5.i
  %79 = tail call dereferenceable_or_null(280) ptr @malloc(i64 noundef 280) #13
  %80 = icmp eq ptr %79, null
  br i1 %80, label %81, label %nbody_make_bodies.exit.i

81:                                               ; preds = %else12.i
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

nbody_make_bodies.exit.i:                         ; preds = %else12.i
  %array.i.i.i = insertvalue %struct.Array { i32 5, ptr undef }, ptr %79, 1
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(48) %79, i8 0, i64 24, i1 false)
  %slot1.i.i.i = getelementptr inbounds nuw i8, ptr %79, i64 56
  %slot1.repack14.i.i.i = getelementptr inbounds nuw i8, ptr %79, i64 64
  store <2 x double> <double f0x40135DA0343CD92C, double f0xBFF290ABC01FDB7C>, ptr %slot1.i.i.i, align 8
  %slot1.repack16.i.i.i = getelementptr inbounds nuw i8, ptr %79, i64 72
  %slot1.repack18.i.i.i = getelementptr inbounds nuw i8, ptr %79, i64 80
  store <2 x double> <double f0xBFBA86F96C25EBF0, double f0x3FE367069B93CCBC>, ptr %slot1.repack16.i.i.i, align 8
  %slot1.repack20.i.i.i = getelementptr inbounds nuw i8, ptr %79, i64 88
  %slot1.repack22.i.i.i = getelementptr inbounds nuw i8, ptr %79, i64 96
  store <2 x double> <double f0x40067EF2F57D949B, double f0xBF99D2D79A5A0715>, ptr %slot1.repack20.i.i.i, align 8
  %slot1.repack24.i.i.i = getelementptr inbounds nuw i8, ptr %79, i64 104
  %slot2.i.i.i = getelementptr inbounds nuw i8, ptr %79, i64 112
  store <2 x double> <double f0x3FA34C95D9AB33D8, double f0x4020AFCDC332CA67>, ptr %slot1.repack24.i.i.i, align 8
  %slot2.repack27.i.i.i = getelementptr inbounds nuw i8, ptr %79, i64 120
  %slot2.repack29.i.i.i = getelementptr inbounds nuw i8, ptr %79, i64 128
  store <2 x double> <double f0x40107FCB31DE01B0, double f0xBFD9D353E1EB467C>, ptr %slot2.repack27.i.i.i, align 8
  %slot2.repack31.i.i.i = getelementptr inbounds nuw i8, ptr %79, i64 136
  %slot2.repack33.i.i.i = getelementptr inbounds nuw i8, ptr %79, i64 144
  store <2 x double> <double f0xBFF02C21B8879442, double f0x3FFD35E9BF1F8F13>, ptr %slot2.repack31.i.i.i, align 8
  %slot2.repack35.i.i.i = getelementptr inbounds nuw i8, ptr %79, i64 152
  %slot2.repack37.i.i.i = getelementptr inbounds nuw i8, ptr %79, i64 160
  store <2 x double> <double f0x3F813C485F1123B4, double f0x3F871D490D07C637>, ptr %slot2.repack35.i.i.i, align 8
  %slot3.i.i.i = getelementptr inbounds nuw i8, ptr %79, i64 168
  %slot3.repack40.i.i.i = getelementptr inbounds nuw i8, ptr %79, i64 176
  store <2 x double> <double f0x4029C9EACEA7D9CF, double f0xC02E38E8D626667E>, ptr %slot3.i.i.i, align 8
  %slot3.repack42.i.i.i = getelementptr inbounds nuw i8, ptr %79, i64 184
  %slot3.repack44.i.i.i = getelementptr inbounds nuw i8, ptr %79, i64 192
  store <2 x double> <double f0xBFCC9557BE257DA0, double f0x3FF1531CA9911BEF>, ptr %slot3.repack42.i.i.i, align 8
  %slot3.repack46.i.i.i = getelementptr inbounds nuw i8, ptr %79, i64 200
  %slot3.repack48.i.i.i = getelementptr inbounds nuw i8, ptr %79, i64 208
  store <2 x double> <double f0x3FEBCC7F3E54BBC5, double f0xBF862F6BFAF23E7C>, ptr %slot3.repack46.i.i.i, align 8
  %slot3.repack50.i.i.i = getelementptr inbounds nuw i8, ptr %79, i64 216
  %slot4.i.i.i = getelementptr inbounds nuw i8, ptr %79, i64 224
  store <2 x double> <double f0x3F5C3DD29CF41EB3, double f0x402EC267A905572A>, ptr %slot3.repack50.i.i.i, align 8
  %slot4.repack53.i.i.i = getelementptr inbounds nuw i8, ptr %79, i64 232
  %slot4.repack55.i.i.i = getelementptr inbounds nuw i8, ptr %79, i64 240
  store <2 x double> <double f0xC039EB5833C8A220, double f0x3FC6F1F393ABE540>, ptr %slot4.repack53.i.i.i, align 8
  %slot4.repack57.i.i.i = getelementptr inbounds nuw i8, ptr %79, i64 248
  %slot4.repack59.i.i.i = getelementptr inbounds nuw i8, ptr %79, i64 256
  store <2 x double> <double f0x3FEF54B61659BC4A, double f0x3FE307C631C4FBA3>, ptr %slot4.repack57.i.i.i, align 8
  %slot4.repack61.i.i.i = getelementptr inbounds nuw i8, ptr %79, i64 264
  %slot4.repack63.i.i.i = getelementptr inbounds nuw i8, ptr %79, i64 272
  store <2 x double> <double f0xBFA1CB88587665F6, double f0x3F60A8F3531799AC>, ptr %slot4.repack61.i.i.i, align 8
  %old.elt5.i.i.i = getelementptr inbounds nuw i8, ptr %79, i64 24
  %old.elt7.i.i.i = getelementptr inbounds nuw i8, ptr %79, i64 32
  %old.elt9.i.i.i = getelementptr inbounds nuw i8, ptr %79, i64 40
  store <2 x double> <double f0xBF3967E9A7E0D6F3, double f0xBF6AD4ECFE5089FB>, ptr %old.elt5.i.i.i, align 8
  store <2 x double> <double f0x3EF919331F0B8A71, double f0x4043BD3CC9BE45DE>, ptr %old.elt9.i.i.i, align 8
  %82 = tail call fastcc double @nbody_energy(%struct.Array %array.i.i.i)
  %83 = tail call i32 (ptr, i64, ptr, ...) @snprintf(ptr null, i64 0, ptr nonnull @.str.10, i32 9, double %82)
  %84 = icmp slt i32 %83, 0
  br i1 %84, label %85, label %86

85:                                               ; preds = %nbody_make_bodies.exit.i
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.11)
  unreachable

86:                                               ; preds = %nbody_make_bodies.exit.i
  %87 = add nuw i32 %83, 1
  %88 = zext i32 %87 to i64
  %89 = tail call ptr @malloc(i64 noundef %88) #13
  %90 = icmp eq ptr %89, null
  br i1 %90, label %91, label %nbody__anon_147.exit.i

91:                                               ; preds = %86
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

nbody__anon_147.exit.i:                           ; preds = %86
  %92 = tail call i32 (ptr, i64, ptr, ...) @snprintf(ptr nonnull dereferenceable(1) %89, i64 %88, ptr nonnull @.str.10, i32 9, double %82)
  %.fca.0.insert.i.i = insertvalue %struct.Array poison, i32 %83, 0
  %.fca.1.insert.i.i = insertvalue %struct.Array %.fca.0.insert.i.i, ptr %89, 1
  tail call fastcc void @nbody__anon_145(%struct.Array %.fca.1.insert.i.i)
  tail call void @free(ptr noundef nonnull %89)
  %.not3.i.i = icmp eq i32 %76, 0
  br i1 %.not3.i.i, label %nbody_simulate.exit.i, label %tailrec.then.5.lr.ph.i.i

tailrec.then.5.lr.ph.i.i:                         ; preds = %nbody__anon_147.exit.i
  %old.elt1.i.i.i.i = getelementptr inbounds nuw i8, ptr %79, i64 8
  %old.elt3.i.i.i.i = getelementptr inbounds nuw i8, ptr %79, i64 16
  %old.elt3.i.2.i.promoted.i.i = load double, ptr %slot2.repack29.i.i.i, align 8
  %old.elt3.i.3.i.promoted.i.i = load double, ptr %slot3.repack42.i.i.i, align 8
  %old.elt3.i.4.i.promoted.i.i = load double, ptr %slot4.repack55.i.i.i, align 8
  %old.unpack10.i13.i.i.119.pre.i.i = load double, ptr %slot2.repack35.i.i.i, align 8
  %93 = load <2 x double>, ptr %slot2.i.i.i, align 8
  %94 = load <2 x double>, ptr %slot3.i.i.i, align 8
  %95 = load <2 x double>, ptr %slot4.i.i.i, align 8
  %96 = load <2 x double>, ptr %slot2.repack31.i.i.i, align 8
  %97 = load <2 x double>, ptr %slot3.repack44.i.i.i, align 8
  %98 = load <2 x double>, ptr %slot4.repack57.i.i.i, align 8
  %old.elt9.i12.i.i.354.promoted.i.i = load double, ptr %slot4.repack61.i.i.i, align 8
  %old.unpack12.i15.i.i.121.i.i = load double, ptr %slot2.repack37.i.i.i, align 8
  %99 = load <8 x double>, ptr %79, align 8
  %100 = load <6 x double>, ptr %slot1.repack14.i.i.i, align 8
  %old.unpack12.i15.i.i.i.i = load double, ptr %slot1.repack24.i.i.i, align 8
  %101 = load <2 x double>, ptr %slot3.repack48.i.i.i, align 8
  %old.unpack12.i15.i.i.239.i.i = load double, ptr %slot3.repack50.i.i.i, align 8
  %old.unpack12.i15.i.i.357.i.i = load double, ptr %slot4.repack63.i.i.i, align 8
  %102 = shufflevector <8 x double> %99, <8 x double> poison, <4 x i32> <i32 poison, i32 6, i32 poison, i32 poison>
  %103 = shufflevector <6 x double> %100, <6 x double> poison, <8 x i32> <i32 0, i32 1, i32 2, i32 3, i32 4, i32 5, i32 poison, i32 poison>
  %104 = shufflevector <8 x double> %103, <8 x double> %99, <4 x i32> <i32 1, i32 10, i32 poison, i32 poison>
  %105 = insertelement <4 x double> %104, double %old.elt3.i.3.i.promoted.i.i, i64 2
  %106 = insertelement <4 x double> %105, double %old.elt3.i.2.i.promoted.i.i, i64 3
  %107 = shufflevector <8 x double> %103, <8 x double> %99, <4 x i32> <i32 4, i32 13, i32 poison, i32 poison>
  %108 = shufflevector <2 x double> %101, <2 x double> poison, <4 x i32> <i32 0, i32 1, i32 0, i32 poison>
  %109 = shufflevector <4 x double> %107, <4 x double> %108, <4 x i32> <i32 0, i32 1, i32 6, i32 poison>
  %110 = insertelement <4 x double> %109, double %old.unpack10.i13.i.i.119.pre.i.i, i64 3
  %111 = shufflevector <8 x double> %103, <8 x double> %99, <2 x i32> <i32 0, i32 9>
  %112 = shufflevector <6 x double> %100, <6 x double> poison, <2 x i32> <i32 3, i32 5>
  %113 = shufflevector <8 x double> %99, <8 x double> poison, <2 x i32> <i32 6, i32 4>
  %114 = shufflevector <2 x double> %112, <2 x double> %113, <2 x i32> <i32 0, i32 3>
  %115 = shufflevector <8 x double> %99, <8 x double> poison, <2 x i32> <i32 7, i32 0>
  %116 = shufflevector <6 x double> %100, <6 x double> poison, <2 x i32> <i32 2, i32 poison>
  %117 = shufflevector <8 x double> %99, <8 x double> poison, <2 x i32> <i32 poison, i32 3>
  %118 = shufflevector <2 x double> %116, <2 x double> %117, <2 x i32> <i32 0, i32 3>
  %119 = insertelement <2 x double> poison, double %old.unpack12.i15.i.i.357.i.i, i64 0
  %120 = shufflevector <2 x double> %119, <2 x double> poison, <2 x i32> zeroinitializer
  %121 = shufflevector <2 x double> %119, <2 x double> poison, <4 x i32> zeroinitializer
  %122 = shufflevector <2 x double> %113, <2 x double> %112, <2 x i32> <i32 0, i32 3>
  %123 = insertelement <4 x double> %102, double %old.unpack12.i15.i.i.i.i, i64 0
  %124 = insertelement <4 x double> %123, double %old.unpack12.i15.i.i.239.i.i, i64 2
  %125 = insertelement <4 x double> %124, double %old.unpack12.i15.i.i.121.i.i, i64 3
  %126 = shufflevector <8 x double> %99, <8 x double> poison, <2 x i32> <i32 6, i32 6>
  %127 = insertelement <2 x double> %126, double %old.unpack12.i15.i.i.i.i, i64 0
  %128 = insertelement <2 x double> poison, double %old.unpack12.i15.i.i.i.i, i64 0
  %129 = shufflevector <2 x double> %128, <2 x double> poison, <2 x i32> zeroinitializer
  %130 = insertelement <2 x double> poison, double %old.unpack12.i15.i.i.239.i.i, i64 0
  %131 = shufflevector <2 x double> %130, <2 x double> poison, <2 x i32> zeroinitializer
  %132 = insertelement <2 x double> poison, double %old.unpack12.i15.i.i.121.i.i, i64 0
  %133 = shufflevector <2 x double> %132, <2 x double> poison, <2 x i32> zeroinitializer
  %134 = shufflevector <2 x double> %122, <2 x double> poison, <4 x i32> <i32 0, i32 1, i32 0, i32 0>
  %135 = shufflevector <2 x double> %112, <2 x double> %113, <4 x i32> <i32 1, i32 2, i32 poison, i32 poison>
  %136 = insertelement <4 x double> %135, double %old.unpack12.i15.i.i.121.i.i, i64 3
  %137 = shufflevector <4 x double> %136, <4 x double> %108, <4 x i32> <i32 0, i32 1, i32 5, i32 3>
  %138 = shufflevector <4 x double> %136, <4 x double> poison, <2 x i32> <i32 3, i32 3>
  %139 = shufflevector <2 x double> %101, <2 x double> poison, <2 x i32> <i32 1, i32 1>
  %140 = shufflevector <4 x double> %136, <4 x double> poison, <4 x i32> <i32 3, i32 3, i32 0, i32 0>
  %141 = shufflevector <4 x double> %137, <4 x double> poison, <4 x i32> <i32 2, i32 2, i32 2, i32 3>
  br label %tailrec.then.5.i.i

tailrec.then.5.i.i:                               ; preds = %tailrec.then.5.i.i, %tailrec.then.5.lr.ph.i.i
  %old.unpack10.i13.i.i.35597.i.i = phi double [ %old.elt9.i12.i.i.354.promoted.i.i, %tailrec.then.5.lr.ph.i.i ], [ %265, %tailrec.then.5.i.i ]
  %old.unpack4.i7.i.i.34991.i.i = phi double [ %old.elt3.i.4.i.promoted.i.i, %tailrec.then.5.lr.ph.i.i ], [ %368, %tailrec.then.5.i.i ]
  %142 = phi i32 [ %77, %tailrec.then.5.lr.ph.i.i ], [ %369, %tailrec.then.5.i.i ]
  %143 = phi <4 x double> [ %106, %tailrec.then.5.lr.ph.i.i ], [ %364, %tailrec.then.5.i.i ]
  %144 = phi <4 x double> [ %110, %tailrec.then.5.lr.ph.i.i ], [ %354, %tailrec.then.5.i.i ]
  %145 = phi <2 x double> [ %111, %tailrec.then.5.lr.ph.i.i ], [ %359, %tailrec.then.5.i.i ]
  %146 = phi <2 x double> [ %114, %tailrec.then.5.lr.ph.i.i ], [ %338, %tailrec.then.5.i.i ]
  %147 = phi <2 x double> [ %115, %tailrec.then.5.lr.ph.i.i ], [ %358, %tailrec.then.5.i.i ]
  %148 = phi <2 x double> [ %118, %tailrec.then.5.lr.ph.i.i ], [ %337, %tailrec.then.5.i.i ]
  %149 = phi <2 x double> [ %93, %tailrec.then.5.lr.ph.i.i ], [ %361, %tailrec.then.5.i.i ]
  %150 = phi <2 x double> [ %96, %tailrec.then.5.lr.ph.i.i ], [ %350, %tailrec.then.5.i.i ]
  %151 = phi <2 x double> [ %95, %tailrec.then.5.lr.ph.i.i ], [ %366, %tailrec.then.5.i.i ]
  %152 = phi <2 x double> [ %94, %tailrec.then.5.lr.ph.i.i ], [ %363, %tailrec.then.5.i.i ]
  %153 = phi <2 x double> [ %97, %tailrec.then.5.lr.ph.i.i ], [ %353, %tailrec.then.5.i.i ]
  %154 = phi <2 x double> [ %98, %tailrec.then.5.lr.ph.i.i ], [ %263, %tailrec.then.5.i.i ]
  %shift = shufflevector <2 x double> %147, <2 x double> poison, <2 x i32> <i32 1, i32 poison>
  %foldExtExtBinop = fsub <2 x double> %shift, %147
  %foldExtExtBinop142 = fmul <2 x double> %foldExtExtBinop, %foldExtExtBinop
  %155 = shufflevector <2 x double> %145, <2 x double> poison, <4 x i32> <i32 0, i32 1, i32 poison, i32 poison>
  %156 = shufflevector <4 x double> %143, <4 x double> %155, <2 x i32> <i32 1, i32 5>
  %157 = shufflevector <4 x double> %143, <4 x double> %155, <2 x i32> <i32 0, i32 4>
  %158 = fsub <2 x double> %156, %157
  %159 = fmul <2 x double> %158, %158
  %shift144 = shufflevector <2 x double> %159, <2 x double> poison, <2 x i32> <i32 1, i32 poison>
  %foldExtExtBinop145 = fadd <2 x double> %shift144, %foldExtExtBinop142
  %foldExtExtBinop147 = fadd <2 x double> %159, %foldExtExtBinop145
  %160 = extractelement <2 x double> %foldExtExtBinop147, i64 0
  %161 = tail call double @llvm.sqrt.f64(double %160)
  %162 = fmul double %160, %161
  %163 = shufflevector <2 x double> %149, <2 x double> poison, <2 x i32> zeroinitializer
  %164 = fsub <2 x double> %147, %163
  %165 = shufflevector <2 x double> %149, <2 x double> poison, <2 x i32> <i32 1, i32 1>
  %166 = fsub <2 x double> %145, %165
  %167 = shufflevector <4 x double> %143, <4 x double> poison, <4 x i32> <i32 0, i32 1, i32 0, i32 0>
  %168 = shufflevector <4 x double> %143, <4 x double> poison, <4 x i32> <i32 3, i32 3, i32 2, i32 3>
  %169 = fsub <4 x double> %167, %168
  %170 = shufflevector <2 x double> %152, <2 x double> poison, <2 x i32> zeroinitializer
  %171 = fsub <2 x double> %147, %170
  %172 = shufflevector <2 x double> %152, <2 x double> poison, <2 x i32> <i32 1, i32 1>
  %173 = fsub <2 x double> %145, %172
  %174 = shufflevector <4 x double> %143, <4 x double> poison, <4 x i32> <i32 0, i32 1, i32 3, i32 3>
  %175 = shufflevector <4 x double> %143, <4 x double> poison, <4 x i32> <i32 2, i32 2, i32 2, i32 2>
  %176 = fsub <4 x double> %174, %175
  %177 = shufflevector <2 x double> %151, <2 x double> poison, <2 x i32> zeroinitializer
  %178 = fsub <2 x double> %147, %177
  %179 = shufflevector <2 x double> %151, <2 x double> poison, <2 x i32> <i32 1, i32 1>
  %180 = fsub <2 x double> %145, %179
  %181 = insertelement <4 x double> poison, double %old.unpack4.i7.i.i.34991.i.i, i64 0
  %182 = shufflevector <4 x double> %181, <4 x double> poison, <4 x i32> zeroinitializer
  %183 = fsub <4 x double> %143, %182
  %184 = fmul <2 x double> %164, %164
  %185 = fmul <2 x double> %166, %166
  %186 = fadd <2 x double> %185, %184
  %187 = fmul <4 x double> %169, %169
  %188 = shufflevector <4 x double> %187, <4 x double> poison, <2 x i32> <i32 0, i32 1>
  %189 = fadd <2 x double> %188, %186
  %190 = tail call <2 x double> @llvm.sqrt.v2f64(<2 x double> %189)
  %191 = fsub <2 x double> %149, %152
  %192 = fsub <2 x double> %149, %151
  %193 = fsub <2 x double> %152, %151
  %194 = shufflevector <2 x double> %178, <2 x double> %192, <4 x i32> <i32 0, i32 1, i32 poison, i32 2>
  %195 = shufflevector <2 x double> %193, <2 x double> poison, <4 x i32> <i32 0, i32 1, i32 poison, i32 poison>
  %196 = shufflevector <4 x double> %194, <4 x double> %195, <4 x i32> <i32 0, i32 1, i32 4, i32 3>
  %197 = fmul <4 x double> %196, %196
  %198 = shufflevector <2 x double> %180, <2 x double> %192, <4 x i32> <i32 0, i32 1, i32 poison, i32 3>
  %199 = shufflevector <4 x double> %198, <4 x double> %195, <4 x i32> <i32 0, i32 1, i32 5, i32 3>
  %200 = fmul <4 x double> %199, %199
  %201 = shufflevector <2 x double> %foldExtExtBinop, <2 x double> poison, <2 x i32> zeroinitializer
  %202 = fmul <2 x double> %122, %201
  %203 = fmul <2 x double> %171, %171
  %204 = fmul <2 x double> %173, %173
  %205 = fadd <2 x double> %204, %203
  %206 = shufflevector <4 x double> %169, <4 x double> %176, <2 x i32> <i32 2, i32 5>
  %207 = fmul <2 x double> %206, %206
  %208 = extractelement <4 x double> %176, i64 2
  %209 = fmul double %208, %208
  %210 = insertelement <4 x double> poison, double %209, i64 2
  %211 = shufflevector <2 x double> %205, <2 x double> poison, <4 x i32> <i32 0, i32 1, i32 poison, i32 poison>
  %212 = shufflevector <2 x double> %207, <2 x double> poison, <4 x i32> <i32 0, i32 1, i32 poison, i32 poison>
  %213 = shufflevector <2 x double> %189, <2 x double> poison, <3 x i32> <i32 0, i32 1, i32 poison>
  %214 = shufflevector <2 x double> %190, <2 x double> poison, <3 x i32> <i32 1, i32 0, i32 poison>
  %215 = shufflevector <2 x double> %158, <2 x double> poison, <2 x i32> <i32 1, i32 1>
  %216 = fmul <2 x double> %122, %215
  %217 = shufflevector <4 x double> %143, <4 x double> poison, <4 x i32> <i32 poison, i32 poison, i32 1, i32 1>
  %218 = fsub <4 x double> %217, %143
  %219 = shufflevector <2 x double> %158, <2 x double> poison, <4 x i32> <i32 0, i32 0, i32 poison, i32 poison>
  %220 = shufflevector <4 x double> %219, <4 x double> %218, <4 x i32> <i32 0, i32 1, i32 6, i32 7>
  %221 = fmul <4 x double> %134, %220
  %222 = fadd <4 x double> %200, %197
  %223 = fmul <4 x double> %183, %183
  %224 = fadd <4 x double> %223, %222
  %225 = tail call <4 x double> @llvm.sqrt.v4f64(<4 x double> %224)
  %226 = fmul <4 x double> %224, %225
  %227 = fdiv <4 x double> splat (double 1.000000e-02), %226
  %228 = fmul <4 x double> %137, %183
  %229 = fmul <4 x double> %228, %227
  %230 = extractelement <4 x double> %229, i64 1
  %231 = fadd double %old.unpack10.i13.i.i.35597.i.i, %230
  %232 = fmul <2 x double> %138, %164
  %233 = fmul <2 x double> %138, %166
  %234 = fmul <2 x double> %139, %171
  %235 = fmul <2 x double> %139, %173
  %236 = fmul <2 x double> %127, %171
  %237 = fmul <2 x double> %127, %173
  %238 = fmul <4 x double> %140, %169
  %239 = fmul <2 x double> %120, %178
  %240 = shufflevector <4 x double> %227, <4 x double> poison, <2 x i32> <i32 0, i32 1>
  %241 = fmul <2 x double> %239, %240
  %242 = fmul <2 x double> %120, %180
  %243 = fmul <2 x double> %242, %240
  %244 = extractelement <4 x double> %229, i64 0
  %245 = fadd double %244, %231
  %246 = fmul <4 x double> %141, %176
  %247 = shufflevector <4 x double> %246, <4 x double> poison, <4 x i32> <i32 0, i32 1, i32 3, i32 2>
  %248 = extractelement <4 x double> %229, i64 3
  %249 = fadd double %248, %245
  %250 = fmul <4 x double> %121, %183
  %251 = fmul <4 x double> %250, %227
  %252 = fmul <4 x double> %125, %196
  %253 = fmul <4 x double> %252, %227
  %254 = fmul <4 x double> %125, %199
  %255 = fmul <4 x double> %254, %227
  %256 = shufflevector <4 x double> %253, <4 x double> %255, <2 x i32> <i32 1, i32 5>
  %257 = fadd <2 x double> %154, %256
  %258 = shufflevector <4 x double> %253, <4 x double> %255, <2 x i32> <i32 0, i32 4>
  %259 = fadd <2 x double> %258, %257
  %260 = shufflevector <4 x double> %253, <4 x double> %255, <2 x i32> <i32 3, i32 7>
  %261 = fadd <2 x double> %260, %259
  %262 = shufflevector <4 x double> %253, <4 x double> %255, <2 x i32> <i32 2, i32 6>
  %263 = fadd <2 x double> %262, %261
  %264 = extractelement <4 x double> %229, i64 2
  %265 = fadd double %264, %249
  %266 = shufflevector <2 x double> %147, <2 x double> %145, <2 x i32> <i32 1, i32 3>
  %267 = fsub <2 x double> %266, %149
  %268 = fmul <2 x double> %126, %267
  %269 = shufflevector <2 x double> %147, <2 x double> %145, <2 x i32> <i32 0, i32 2>
  %270 = fsub <2 x double> %269, %149
  %271 = fmul <2 x double> %129, %270
  %272 = fmul <2 x double> %191, %191
  %shift149 = shufflevector <2 x double> %272, <2 x double> poison, <2 x i32> <i32 1, i32 poison>
  %foldExtExtBinop150 = fadd <2 x double> %shift149, %272
  %273 = fmul <2 x double> %131, %191
  %274 = fmul <2 x double> %133, %191
  %275 = fmul <2 x double> %120, %192
  %276 = fmul <2 x double> %120, %193
  %277 = shufflevector <2 x double> %foldExtExtBinop150, <2 x double> poison, <4 x i32> <i32 0, i32 poison, i32 poison, i32 poison>
  %278 = shufflevector <4 x double> %210, <4 x double> %277, <4 x i32> <i32 poison, i32 poison, i32 2, i32 4>
  %279 = shufflevector <4 x double> %211, <4 x double> %278, <4 x i32> <i32 0, i32 1, i32 6, i32 7>
  %280 = shufflevector <4 x double> %277, <4 x double> %210, <4 x i32> <i32 poison, i32 poison, i32 0, i32 6>
  %281 = shufflevector <4 x double> %212, <4 x double> %280, <4 x i32> <i32 0, i32 1, i32 6, i32 7>
  %282 = fadd <4 x double> %279, %281
  %283 = tail call <4 x double> @llvm.sqrt.v4f64(<4 x double> %282)
  %284 = shufflevector <4 x double> %283, <4 x double> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 2>
  %285 = shufflevector <4 x double> %282, <4 x double> poison, <3 x i32> <i32 poison, i32 poison, i32 0>
  %286 = shufflevector <3 x double> %213, <3 x double> %285, <4 x i32> <i32 0, i32 1, i32 5, i32 0>
  %287 = shufflevector <4 x double> %283, <4 x double> poison, <3 x i32> <i32 poison, i32 poison, i32 0>
  %288 = shufflevector <3 x double> %214, <3 x double> %287, <4 x i32> <i32 1, i32 0, i32 5, i32 1>
  %289 = fmul <4 x double> %286, %288
  %290 = fmul <4 x double> %282, %284
  %291 = shufflevector <4 x double> %289, <4 x double> poison, <3 x i32> <i32 poison, i32 1, i32 poison>
  %292 = insertelement <3 x double> %291, double %162, i64 0
  %293 = shufflevector <3 x double> %292, <3 x double> poison, <4 x i32> <i32 0, i32 1, i32 poison, i32 poison>
  %294 = shufflevector <4 x double> %293, <4 x double> %290, <4 x i32> <i32 0, i32 0, i32 5, i32 1>
  %295 = fdiv <4 x double> splat (double 1.000000e-02), %294
  %296 = shufflevector <4 x double> %295, <4 x double> poison, <2 x i32> zeroinitializer
  %297 = fmul <2 x double> %202, %296
  %298 = fadd <2 x double> %148, %297
  %299 = fsub <2 x double> %148, %297
  %300 = shufflevector <2 x double> %298, <2 x double> %299, <2 x i32> <i32 0, i32 3>
  %301 = fmul <2 x double> %216, %296
  %302 = fadd <2 x double> %146, %301
  %303 = fsub <2 x double> %146, %301
  %304 = shufflevector <2 x double> %302, <2 x double> %303, <2 x i32> <i32 0, i32 3>
  %305 = fdiv <4 x double> splat (double 1.000000e-02), %289
  %306 = shufflevector <4 x double> %295, <4 x double> poison, <2 x i32> <i32 3, i32 3>
  %307 = fmul <2 x double> %268, %306
  %308 = fadd <2 x double> %150, %307
  %309 = fdiv <4 x double> splat (double 1.000000e-02), %290
  %310 = fmul <4 x double> %221, %295
  %311 = fsub <4 x double> %144, %310
  %312 = fadd <4 x double> %144, %310
  %313 = shufflevector <4 x double> %312, <4 x double> %311, <4 x i32> <i32 0, i32 5, i32 2, i32 3>
  %314 = shufflevector <4 x double> %305, <4 x double> poison, <2 x i32> <i32 0, i32 1>
  %315 = fmul <2 x double> %232, %314
  %316 = fsub <2 x double> %300, %315
  %317 = fmul <2 x double> %233, %314
  %318 = fsub <2 x double> %304, %317
  %319 = shufflevector <4 x double> %305, <4 x double> poison, <2 x i32> zeroinitializer
  %320 = fmul <2 x double> %271, %319
  %321 = fadd <2 x double> %320, %308
  %322 = shufflevector <4 x double> %305, <4 x double> %295, <2 x i32> <i32 2, i32 6>
  %323 = fmul <2 x double> %234, %322
  %324 = fsub <2 x double> %316, %323
  %325 = fmul <2 x double> %235, %322
  %326 = fsub <2 x double> %318, %325
  %327 = fmul <2 x double> %236, %322
  %328 = fmul <2 x double> %237, %322
  %329 = shufflevector <2 x double> %327, <2 x double> %328, <2 x i32> <i32 1, i32 3>
  %330 = fadd <2 x double> %153, %329
  %331 = shufflevector <2 x double> %327, <2 x double> %328, <2 x i32> <i32 0, i32 2>
  %332 = fadd <2 x double> %331, %330
  %333 = fmul <4 x double> %238, %305
  %334 = fsub <4 x double> %313, %333
  %335 = fadd <4 x double> %313, %333
  %336 = shufflevector <4 x double> %334, <4 x double> %335, <4 x i32> <i32 0, i32 1, i32 6, i32 7>
  %337 = fsub <2 x double> %324, %241
  %338 = fsub <2 x double> %326, %243
  %339 = shufflevector <4 x double> %309, <4 x double> poison, <2 x i32> <i32 2, i32 2>
  %340 = fmul <2 x double> %273, %339
  %341 = fsub <2 x double> %321, %340
  %342 = fmul <2 x double> %274, %339
  %343 = fadd <2 x double> %342, %332
  %344 = fmul <4 x double> %247, %309
  %345 = fsub <4 x double> %336, %344
  %346 = fadd <4 x double> %336, %344
  %347 = shufflevector <4 x double> %345, <4 x double> %346, <4 x i32> <i32 0, i32 1, i32 6, i32 3>
  %348 = shufflevector <4 x double> %227, <4 x double> poison, <2 x i32> <i32 3, i32 3>
  %349 = fmul <2 x double> %275, %348
  %350 = fsub <2 x double> %341, %349
  %351 = shufflevector <4 x double> %227, <4 x double> poison, <2 x i32> <i32 2, i32 2>
  %352 = fmul <2 x double> %276, %351
  %353 = fsub <2 x double> %343, %352
  %354 = fsub <4 x double> %347, %251
  %355 = fmul <2 x double> %337, splat (double 1.000000e-02)
  %356 = fmul <2 x double> %338, splat (double 1.000000e-02)
  %357 = fmul <4 x double> %354, splat (double 1.000000e-02)
  %358 = fadd <2 x double> %147, %355
  %359 = fadd <2 x double> %145, %356
  %360 = fmul <2 x double> %350, splat (double 1.000000e-02)
  %361 = fadd <2 x double> %149, %360
  %362 = fmul <2 x double> %353, splat (double 1.000000e-02)
  %363 = fadd <2 x double> %152, %362
  %364 = fadd <4 x double> %143, %357
  %365 = fmul <2 x double> %263, splat (double 1.000000e-02)
  %366 = fadd <2 x double> %151, %365
  %367 = fmul double %265, 1.000000e-02
  %368 = fadd double %old.unpack4.i7.i.i.34991.i.i, %367
  %369 = add nsw i32 %142, -1
  %.not.i.i = icmp eq i32 %369, 0
  br i1 %.not.i.i, label %tailrec.else.5.loopexit.i.i, label %tailrec.then.5.i.i

tailrec.else.5.loopexit.i.i:                      ; preds = %tailrec.then.5.i.i
  %370 = extractelement <2 x double> %337, i64 0
  store double %370, ptr %slot1.repack18.i.i.i, align 8
  %371 = extractelement <2 x double> %338, i64 0
  store double %371, ptr %slot1.repack20.i.i.i, align 8
  %372 = extractelement <4 x double> %354, i64 0
  store double %372, ptr %slot1.repack22.i.i.i, align 8
  %373 = extractelement <2 x double> %350, i64 0
  store double %373, ptr %slot2.repack31.i.i.i, align 8
  %374 = extractelement <2 x double> %350, i64 1
  store double %374, ptr %slot2.repack33.i.i.i, align 8
  %375 = extractelement <4 x double> %354, i64 3
  store double %375, ptr %slot2.repack35.i.i.i, align 8
  %376 = extractelement <2 x double> %363, i64 0
  store double %376, ptr %slot3.i.i.i, align 8
  %377 = extractelement <2 x double> %363, i64 1
  store double %377, ptr %slot3.repack40.i.i.i, align 8
  %378 = extractelement <4 x double> %364, i64 2
  store double %378, ptr %slot3.repack42.i.i.i, align 8
  %379 = extractelement <2 x double> %353, i64 0
  store double %379, ptr %slot3.repack44.i.i.i, align 8
  %380 = extractelement <2 x double> %353, i64 1
  store double %380, ptr %slot3.repack46.i.i.i, align 8
  %381 = extractelement <4 x double> %354, i64 2
  store double %381, ptr %slot3.repack48.i.i.i, align 8
  %382 = extractelement <2 x double> %366, i64 0
  store double %382, ptr %slot4.i.i.i, align 8
  %383 = extractelement <2 x double> %366, i64 1
  store double %383, ptr %slot4.repack53.i.i.i, align 8
  store double %368, ptr %slot4.repack55.i.i.i, align 8
  %384 = extractelement <2 x double> %263, i64 0
  store double %384, ptr %slot4.repack57.i.i.i, align 8
  %385 = extractelement <2 x double> %263, i64 1
  store double %385, ptr %slot4.repack59.i.i.i, align 8
  store double %265, ptr %slot4.repack61.i.i.i, align 8
  %386 = extractelement <2 x double> %337, i64 1
  store double %386, ptr %old.elt5.i.i.i, align 8
  %387 = extractelement <2 x double> %338, i64 1
  store double %387, ptr %old.elt7.i.i.i, align 8
  %388 = extractelement <4 x double> %354, i64 1
  store double %388, ptr %old.elt9.i.i.i, align 8
  %389 = extractelement <2 x double> %358, i64 0
  store double %389, ptr %slot1.i.i.i, align 8
  %390 = extractelement <2 x double> %359, i64 0
  store double %390, ptr %slot1.repack14.i.i.i, align 8
  %391 = extractelement <4 x double> %364, i64 0
  store double %391, ptr %slot1.repack16.i.i.i, align 8
  %392 = extractelement <2 x double> %361, i64 0
  store double %392, ptr %slot2.i.i.i, align 8
  %393 = extractelement <2 x double> %361, i64 1
  store double %393, ptr %slot2.repack27.i.i.i, align 8
  %394 = extractelement <4 x double> %364, i64 3
  store double %394, ptr %slot2.repack29.i.i.i, align 8
  %395 = extractelement <2 x double> %358, i64 1
  store double %395, ptr %79, align 8
  %396 = extractelement <2 x double> %359, i64 1
  store double %396, ptr %old.elt1.i.i.i.i, align 8
  %397 = extractelement <4 x double> %364, i64 1
  store double %397, ptr %old.elt3.i.i.i.i, align 8
  br label %nbody_simulate.exit.i

nbody_simulate.exit.i:                            ; preds = %tailrec.else.5.loopexit.i.i, %nbody__anon_147.exit.i
  %398 = tail call fastcc double @nbody_energy(%struct.Array %array.i.i.i)
  %399 = tail call i32 (ptr, i64, ptr, ...) @snprintf(ptr null, i64 0, ptr nonnull @.str.10, i32 9, double %398)
  %400 = icmp slt i32 %399, 0
  br i1 %400, label %401, label %402

401:                                              ; preds = %nbody_simulate.exit.i
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.11)
  unreachable

402:                                              ; preds = %nbody_simulate.exit.i
  %403 = add nuw i32 %399, 1
  %404 = zext i32 %403 to i64
  %405 = tail call ptr @malloc(i64 noundef %404) #13
  %406 = icmp eq ptr %405, null
  br i1 %406, label %407, label %nbody___free_Array_AN23_004e0062006f00640079003a003a0074007900700065007300740072007500630074003a003a0042006f00640079.exit.i

407:                                              ; preds = %402
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

nbody___free_Array_AN23_004e0062006f00640079003a003a0074007900700065007300740072007500630074003a003a0042006f00640079.exit.i: ; preds = %402
  %408 = tail call i32 (ptr, i64, ptr, ...) @snprintf(ptr nonnull dereferenceable(1) %405, i64 %404, ptr nonnull @.str.10, i32 9, double %398)
  %.fca.0.insert.i3.i = insertvalue %struct.Array poison, i32 %399, 0
  %.fca.1.insert.i4.i = insertvalue %struct.Array %.fca.0.insert.i3.i, ptr %405, 1
  tail call fastcc void @nbody__anon_145(%struct.Array %.fca.1.insert.i4.i)
  tail call void @free(ptr noundef nonnull %405)
  tail call void @free(ptr noundef nonnull %79)
  br label %nbody_main.exit

nbody_main.exit:                                  ; preds = %then11.i, %nbody___free_Array_AN23_004e0062006f00640079003a003a0074007900700065007300740072007500630074003a003a0042006f00640079.exit.i
  %409 = phi i32 [ 1, %then11.i ], [ 0, %nbody___free_Array_AN23_004e0062006f00640079003a003a0074007900700065007300740072007500630074003a003a0042006f00640079.exit.i ]
  %410 = load ptr, ptr @stdout_buffer, align 8, !tbaa !10
  %411 = icmp eq ptr %410, null
  br i1 %411, label %412, label %423

412:                                              ; preds = %nbody_main.exit
  %413 = tail call dereferenceable_or_null(32) ptr @malloc(i64 noundef 32) #13
  %414 = icmp eq ptr %413, null
  br i1 %414, label %415, label %416

415:                                              ; preds = %412
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

416:                                              ; preds = %412
  store <2 x i64> <i64 8192, i64 0>, ptr %413, align 8, !tbaa !12
  %417 = getelementptr inbounds nuw i8, ptr %413, i64 24
  store i32 1, ptr %417, align 8, !tbaa !14
  %418 = tail call dereferenceable_or_null(8192) ptr @malloc(i64 noundef 8192) #13
  %419 = getelementptr inbounds nuw i8, ptr %413, i64 16
  store ptr %418, ptr %419, align 8, !tbaa !17
  %420 = icmp eq ptr %418, null
  br i1 %420, label %421, label %422

421:                                              ; preds = %416
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.31)
  unreachable

422:                                              ; preds = %416
  store ptr %413, ptr @stdout_buffer, align 8, !tbaa !10
  br label %427

423:                                              ; preds = %nbody_main.exit
  %424 = getelementptr inbounds nuw i8, ptr %410, i64 16
  %425 = load ptr, ptr %424, align 8, !tbaa !17
  %426 = icmp eq ptr %425, null
  br i1 %426, label %mml_sys_flush.exit, label %427

427:                                              ; preds = %423, %422
  %428 = phi ptr [ %413, %422 ], [ %410, %423 ]
  %429 = phi ptr [ %418, %422 ], [ %425, %423 ]
  %430 = getelementptr inbounds nuw i8, ptr %428, i64 8
  %431 = load i64, ptr %430, align 8, !tbaa !18
  %432 = icmp eq i64 %431, 0
  br i1 %432, label %mml_sys_flush.exit, label %433

433:                                              ; preds = %427
  %434 = getelementptr inbounds nuw i8, ptr %428, i64 24
  %435 = load i32, ptr %434, align 8, !tbaa !14
  %436 = tail call i64 @"\01_write"(i32 noundef %435, ptr noundef nonnull %429, i64 noundef %431) #14
  store i64 0, ptr %430, align 8, !tbaa !18
  br label %mml_sys_flush.exit

mml_sys_flush.exit:                               ; preds = %423, %427, %433
  %empty.i = icmp eq i64 %.pre-phi.i.i, 0
  br i1 %empty.i, label %done.i, label %visit.i

visit.i:                                          ; preds = %mml_sys_flush.exit, %nbody__anon_147.exit.i2
  %indvars.iv.i = phi i64 [ %indvars.iv.next.i, %nbody__anon_147.exit.i2 ], [ 0, %mml_sys_flush.exit ]
  %slot.i = getelementptr inbounds nuw [16 x i8], ptr %11, i64 %indvars.iv.i
  %437 = getelementptr inbounds nuw i8, ptr %slot.i, i64 8
  %.fca.1.extract.i.i1 = load ptr, ptr %437, align 8
  %438 = icmp eq ptr %.fca.1.extract.i.i1, null
  br i1 %438, label %nbody__anon_147.exit.i2, label %439

439:                                              ; preds = %visit.i
  tail call void @free(ptr noundef nonnull %.fca.1.extract.i.i1)
  br label %nbody__anon_147.exit.i2

nbody__anon_147.exit.i2:                          ; preds = %439, %visit.i
  %indvars.iv.next.i = add nuw nsw i64 %indvars.iv.i, 1
  %exitcond.not.i = icmp eq i64 %indvars.iv.next.i, %.pre-phi.i.i
  br i1 %exitcond.not.i, label %done.thread.i, label %visit.i

done.i:                                           ; preds = %mml_sys_flush.exit
  %440 = icmp eq ptr %11, null
  br i1 %440, label %nbody___free_Array_AN23_007300740064006c00690062003a003a0074007900700065006400650066003a003a0053007400720069006e0067.exit, label %done.thread.i

done.thread.i:                                    ; preds = %nbody__anon_147.exit.i2, %done.i
  tail call void @free(ptr noundef nonnull %11)
  br label %nbody___free_Array_AN23_007300740064006c00690062003a003a0074007900700065006400650066003a003a0053007400720069006e0067.exit

nbody___free_Array_AN23_007300740064006c00690062003a003a0074007900700065006400650066003a003a0053007400720069006e0067.exit: ; preds = %done.i, %done.thread.i
  ret i32 %409
}

; Function Attrs: mustprogress nofree nounwind willreturn allockind("alloc,uninitialized") allocsize(0) memory(inaccessiblemem: readwrite, errnomem: write)
declare noalias noundef ptr @malloc(i64 noundef) local_unnamed_addr #4

; Function Attrs: cold noreturn nounwind ssp uwtable(sync)
define internal fastcc void @mml_panic(ptr noundef %0) unnamed_addr #5 {
  %2 = tail call i64 @"\01_write"(i32 noundef 2, ptr noundef nonnull @.str.30, i64 noundef 7) #14
  %3 = tail call i64 @strlen(ptr noundef nonnull dereferenceable(1) %0) #14
  %4 = tail call i64 @"\01_write"(i32 noundef 2, ptr noundef nonnull %0, i64 noundef %3) #14
  %5 = tail call i64 @"\01_write"(i32 noundef 2, ptr noundef nonnull @.str.1, i64 noundef 1) #14
  tail call void @abort() #15
  unreachable
}

declare i64 @"\01_write"(i32 noundef, ptr noundef, i64 noundef) local_unnamed_addr #6

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: read)
declare i64 @strlen(ptr noundef captures(none)) local_unnamed_addr #7

; Function Attrs: cold nofree noreturn nounwind
declare void @abort() local_unnamed_addr #8

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.umin.i64(i64, i64) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #9

; Function Attrs: nofree nounwind
declare noundef i32 @snprintf(ptr noalias noundef writeonly captures(none), i64 noundef, ptr noundef readonly captures(none), ...) local_unnamed_addr #10

; Function Attrs: mustprogress nounwind willreturn allockind("free") memory(argmem: readwrite, inaccessiblemem: readwrite)
declare void @free(ptr allocptr noundef captures(none)) local_unnamed_addr #11

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.smax.i32(i32, i32) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #12

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare <4 x double> @llvm.sqrt.v4f64(<4 x double>) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare <2 x double> @llvm.sqrt.v2f64(<2 x double>) #2

attributes #0 = { inlinehint nounwind "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #1 = { mustprogress nofree norecurse nosync nounwind willreturn memory(read, inaccessiblemem: none, target_mem: none) "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #2 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #3 = { nounwind "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #4 = { mustprogress nofree nounwind willreturn allockind("alloc,uninitialized") allocsize(0) memory(inaccessiblemem: readwrite, errnomem: write) "alloc-family"="malloc" "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #5 = { cold noreturn nounwind ssp uwtable(sync) "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #6 = { "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #7 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: read) "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #8 = { cold nofree noreturn nounwind "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #9 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #10 = { nofree nounwind "target-cpu"="apple-m5" }
attributes #11 = { mustprogress nounwind willreturn allockind("free") memory(argmem: readwrite, inaccessiblemem: readwrite) "alloc-family"="malloc" "frame-pointer"="non-leaf-no-reserve" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m5" "target-features"="+aes,+bf16,+bti,+ccidx,+complxnum,+crc,+cssc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fpac,+fullfp16,+hbc,+i8mm,+jsconv,+lse,+mte,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+sme,+sme-b16b16,+sme-f16f16,+sme-f64f64,+sme-i16i64,+sme2,+sme2p1,+spe-eef,+specres2,+ssbs,+sve-b16b16,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8.6a,+v8.7a,+v8a,+wfxt" }
attributes #12 = { nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #13 = { allocsize(0) }
attributes #14 = { nounwind }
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
