; ModuleID = 'MatMulNested_opt.bc'
source_filename = "llvm-link"
target datalayout = "e-m:o-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-n32:64-S128-Fn32"
target triple = "arm64-apple-macosx26.0.0"

@str.0 = private unnamed_addr constant [16 x i8] c"Trace Checksum: ", align 1
@.str.1 = private unnamed_addr constant [2 x i8] c"\0A\00", align 1
@.str.22 = private unnamed_addr constant [8 x i8] c"panic: \00", align 1
@.str.23 = private unnamed_addr constant [14 x i8] c"out of memory\00", align 1
@stdout_buffer = internal unnamed_addr global ptr null, align 8
@.str.24 = private unnamed_addr constant [27 x i8] c"length exceeds Int32 range\00", align 1

; Function Attrs: nounwind
define internal void @matmulnested_main() local_unnamed_addr #0 {
entry:
  %0 = tail call dereferenceable_or_null(1000000) ptr @malloc(i64 noundef 1000000) #10
  %1 = icmp eq ptr %0, null
  br i1 %1, label %2, label %matmulnested__anon_148.exit

2:                                                ; preds = %entry
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.23)
  unreachable

matmulnested__anon_148.exit:                      ; preds = %entry
  %3 = tail call dereferenceable_or_null(1000000) ptr @malloc(i64 noundef 1000000) #10
  %4 = icmp eq ptr %3, null
  br i1 %4, label %5, label %matmulnested__anon_148.exit2

5:                                                ; preds = %matmulnested__anon_148.exit
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.23)
  unreachable

matmulnested__anon_148.exit2:                     ; preds = %matmulnested__anon_148.exit
  %6 = tail call dereferenceable_or_null(1000000) ptr @malloc(i64 noundef 1000000) #10
  %7 = icmp eq ptr %6, null
  br i1 %7, label %8, label %tailrec.then.12.i.i

8:                                                ; preds = %matmulnested__anon_148.exit2
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.23)
  unreachable

tailrec.then.12.i.i:                              ; preds = %matmulnested__anon_148.exit2, %tailrec.then.12.i.i
  %indvars.iv.i.i = phi i64 [ %indvars.iv.next.i.i, %tailrec.then.12.i.i ], [ 0, %matmulnested__anon_148.exit2 ]
  %9 = phi i32 [ %11, %tailrec.then.12.i.i ], [ 42, %matmulnested__anon_148.exit2 ]
  %10 = mul i32 %9, 25173
  %11 = add i32 %10, 13849
  %.lhs.trunc.i = trunc i32 %11 to i16
  %12 = urem i16 %.lhs.trunc.i, 100
  %.zext.i = zext nneg i16 %12 to i32
  %13 = add nsw i32 %.zext.i, -50
  %14 = getelementptr inbounds nuw [4 x i8], ptr %0, i64 %indvars.iv.i.i
  store i32 %13, ptr %14, align 4, !tbaa !10
  %indvars.iv.next.i.i = add nuw nsw i64 %indvars.iv.i.i, 1
  %exitcond.not.i.i = icmp eq i64 %indvars.iv.next.i.i, 250000
  br i1 %exitcond.not.i.i, label %tailrec.then.12.i.i5, label %tailrec.then.12.i.i

tailrec.then.12.i.i5:                             ; preds = %tailrec.then.12.i.i, %tailrec.then.12.i.i5
  %indvars.iv.i.i6 = phi i64 [ %indvars.iv.next.i.i9, %tailrec.then.12.i.i5 ], [ 0, %tailrec.then.12.i.i ]
  %15 = phi i32 [ %17, %tailrec.then.12.i.i5 ], [ 1337, %tailrec.then.12.i.i ]
  %16 = mul i32 %15, 25173
  %17 = add i32 %16, 13849
  %.lhs.trunc.i7 = trunc i32 %17 to i16
  %18 = urem i16 %.lhs.trunc.i7, 100
  %.zext.i8 = zext nneg i16 %18 to i32
  %19 = add nsw i32 %.zext.i8, -50
  %20 = getelementptr inbounds nuw [4 x i8], ptr %3, i64 %indvars.iv.i.i6
  store i32 %19, ptr %20, align 4, !tbaa !10
  %indvars.iv.next.i.i9 = add nuw nsw i64 %indvars.iv.i.i6, 1
  %exitcond.not.i.i10 = icmp eq i64 %indvars.iv.next.i.i9, 250000
  br i1 %exitcond.not.i.i10, label %tailrec.then.22.i.i, label %tailrec.then.12.i.i5

tailrec.then.22.i.i:                              ; preds = %tailrec.then.12.i.i5, %matmulnested_mat_mul_j_92.exit.loopexit.i.i
  %indvars.iv.i.i12 = phi i64 [ %indvars.iv.next.i.i13, %matmulnested_mat_mul_j_92.exit.loopexit.i.i ], [ 0, %tailrec.then.12.i.i5 ]
  %21 = mul nuw nsw i64 %indvars.iv.i.i12, 500
  %invariant.gep.i.i.i.i = getelementptr [4 x i8], ptr %0, i64 %21
  %invariant.gep.i.i.i = getelementptr [4 x i8], ptr %6, i64 %21
  br label %tailrec.then.24.us.i.i.i

tailrec.then.24.us.i.i.i:                         ; preds = %matmulnested_mat_mul_k_93.exit.loopexit.us.i.i.i, %tailrec.then.22.i.i
  %indvars.iv.i.i.i = phi i64 [ 0, %tailrec.then.22.i.i ], [ %indvars.iv.next.i.i.i, %matmulnested_mat_mul_k_93.exit.loopexit.us.i.i.i ]
  %invariant.gep7.i.us.i.i.i = getelementptr [4 x i8], ptr %3, i64 %indvars.iv.i.i.i
  br label %vector.body

vector.body:                                      ; preds = %vector.body, %tailrec.then.24.us.i.i.i
  %index = phi i64 [ 0, %tailrec.then.24.us.i.i.i ], [ %index.next, %vector.body ]
  %vec.phi = phi i32 [ 0, %tailrec.then.24.us.i.i.i ], [ %35, %vector.body ]
  %vec.phi45 = phi i32 [ 0, %tailrec.then.24.us.i.i.i ], [ %36, %vector.body ]
  %22 = or disjoint i64 %index, 1
  %23 = getelementptr [4 x i8], ptr %invariant.gep.i.i.i.i, i64 %index
  %24 = getelementptr [4 x i8], ptr %invariant.gep.i.i.i.i, i64 %22
  %25 = load i32, ptr %23, align 4, !tbaa !10
  %26 = load i32, ptr %24, align 4, !tbaa !10
  %27 = mul nuw nsw i64 %index, 2000
  %28 = mul nuw nsw i64 %22, 2000
  %29 = getelementptr i8, ptr %invariant.gep7.i.us.i.i.i, i64 %27
  %30 = getelementptr i8, ptr %invariant.gep7.i.us.i.i.i, i64 %28
  %31 = load i32, ptr %29, align 4, !tbaa !10
  %32 = load i32, ptr %30, align 4, !tbaa !10
  %33 = mul nsw i32 %31, %25
  %34 = mul nsw i32 %32, %26
  %35 = add i32 %33, %vec.phi
  %36 = add i32 %34, %vec.phi45
  %index.next = add nuw i64 %index, 2
  %37 = icmp eq i64 %index.next, 500
  br i1 %37, label %matmulnested_mat_mul_k_93.exit.loopexit.us.i.i.i, label %vector.body, !llvm.loop !11

matmulnested_mat_mul_k_93.exit.loopexit.us.i.i.i: ; preds = %vector.body
  %bin.rdx = add i32 %36, %35
  %gep.i.i.i = getelementptr [4 x i8], ptr %invariant.gep.i.i.i, i64 %indvars.iv.i.i.i
  store i32 %bin.rdx, ptr %gep.i.i.i, align 4, !tbaa !10
  %indvars.iv.next.i.i.i = add nuw nsw i64 %indvars.iv.i.i.i, 1
  %exitcond.not.i.i.i = icmp eq i64 %indvars.iv.next.i.i.i, 500
  br i1 %exitcond.not.i.i.i, label %matmulnested_mat_mul_j_92.exit.loopexit.i.i, label %tailrec.then.24.us.i.i.i

matmulnested_mat_mul_j_92.exit.loopexit.i.i:      ; preds = %matmulnested_mat_mul_k_93.exit.loopexit.us.i.i.i
  %indvars.iv.next.i.i13 = add nuw nsw i64 %indvars.iv.i.i12, 1
  %exitcond.not.i.i14 = icmp eq i64 %indvars.iv.next.i.i13, 500
  br i1 %exitcond.not.i.i14, label %vector.body47, label %tailrec.then.22.i.i

vector.body47:                                    ; preds = %matmulnested_mat_mul_j_92.exit.loopexit.i.i, %vector.body47
  %index48 = phi i64 [ %index.next53, %vector.body47 ], [ 0, %matmulnested_mat_mul_j_92.exit.loopexit.i.i ]
  %vec.phi49 = phi i32 [ %53, %vector.body47 ], [ 0, %matmulnested_mat_mul_j_92.exit.loopexit.i.i ]
  %vec.phi50 = phi i32 [ %54, %vector.body47 ], [ 0, %matmulnested_mat_mul_j_92.exit.loopexit.i.i ]
  %vec.phi51 = phi i32 [ %55, %vector.body47 ], [ 0, %matmulnested_mat_mul_j_92.exit.loopexit.i.i ]
  %vec.phi52 = phi i32 [ %56, %vector.body47 ], [ 0, %matmulnested_mat_mul_j_92.exit.loopexit.i.i ]
  %38 = mul nuw nsw i64 %index48, 2004
  %39 = mul nuw i64 %index48, 2004
  %40 = mul nuw i64 %index48, 2004
  %41 = mul nuw i64 %index48, 2004
  %42 = getelementptr inbounds nuw i8, ptr %6, i64 %38
  %43 = getelementptr inbounds nuw i8, ptr %6, i64 %39
  %44 = getelementptr inbounds nuw i8, ptr %43, i64 2004
  %45 = getelementptr inbounds nuw i8, ptr %6, i64 %40
  %46 = getelementptr inbounds nuw i8, ptr %45, i64 4008
  %47 = getelementptr inbounds nuw i8, ptr %6, i64 %41
  %48 = getelementptr inbounds nuw i8, ptr %47, i64 6012
  %49 = load i32, ptr %42, align 4, !tbaa !10
  %50 = load i32, ptr %44, align 4, !tbaa !10
  %51 = load i32, ptr %46, align 4, !tbaa !10
  %52 = load i32, ptr %48, align 4, !tbaa !10
  %53 = add i32 %49, %vec.phi49
  %54 = add i32 %50, %vec.phi50
  %55 = add i32 %51, %vec.phi51
  %56 = add i32 %52, %vec.phi52
  %index.next53 = add nuw i64 %index48, 4
  %57 = icmp eq i64 %index.next53, 500
  br i1 %57, label %matmulnested_trace.exit, label %vector.body47, !llvm.loop !14

matmulnested_trace.exit:                          ; preds = %vector.body47
  %bin.rdx55 = add i32 %54, %53
  %bin.rdx56 = add i32 %55, %bin.rdx55
  %bin.rdx57 = add i32 %56, %bin.rdx56
  %58 = tail call [2 x i64] @int_to_str(i32 %bin.rdx57)
  %.fca.1.extract.i = extractvalue [2 x i64] %58, 1
  %59 = inttoptr i64 %.fca.1.extract.i to ptr
  %.not.i.i = icmp eq i64 %.fca.1.extract.i, 0
  br i1 %.not.i.i, label %60, label %65

60:                                               ; preds = %matmulnested_trace.exit
  %61 = tail call dereferenceable_or_null(17) ptr @malloc(i64 noundef 17) #10
  %62 = icmp eq ptr %61, null
  br i1 %62, label %63, label %matmulnested_op.plus_plus.2.exit.thread

63:                                               ; preds = %60
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.23)
  unreachable

matmulnested_op.plus_plus.2.exit.thread:          ; preds = %60
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 dereferenceable(16) %61, ptr noundef nonnull align 1 dereferenceable(16) @str.0, i64 noundef 16, i1 noundef false) #11
  %64 = getelementptr inbounds nuw i8, ptr %61, i64 16
  store i8 0, ptr %64, align 1, !tbaa !15
  br label %matmulnested__anon_152.exit30

65:                                               ; preds = %matmulnested_trace.exit
  %.fca.0.extract.i = extractvalue [2 x i64] %58, 0
  %sext = shl i64 %.fca.0.extract.i, 32
  %66 = ashr exact i64 %sext, 32
  %67 = add nsw i64 %66, 16
  %68 = icmp ugt i64 %67, 2147483647
  br i1 %68, label %69, label %70

69:                                               ; preds = %65
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.24)
  unreachable

70:                                               ; preds = %65
  %71 = add nsw i64 %66, 17
  %72 = tail call ptr @malloc(i64 noundef %71) #10
  %73 = icmp eq ptr %72, null
  br i1 %73, label %74, label %75

74:                                               ; preds = %70
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.23)
  unreachable

75:                                               ; preds = %70
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 dereferenceable(16) %72, ptr noundef nonnull align 1 dereferenceable(16) @str.0, i64 noundef 16, i1 noundef false) #11
  %76 = getelementptr inbounds nuw i8, ptr %72, i64 16
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %76, ptr noundef nonnull align 1 %59, i64 noundef %66, i1 noundef false) #11
  %77 = getelementptr inbounds nuw i8, ptr %72, i64 %67
  store i8 0, ptr %77, align 1, !tbaa !15
  tail call void @free(ptr noundef nonnull %59)
  br label %matmulnested__anon_152.exit30

matmulnested__anon_152.exit30:                    ; preds = %matmulnested_op.plus_plus.2.exit.thread, %75
  %.in.i.i35 = phi ptr [ %61, %matmulnested_op.plus_plus.2.exit.thread ], [ %72, %75 ]
  %.sroa.0.sroa.0.0.extract.trunc.i.i34 = phi i64 [ 16, %matmulnested_op.plus_plus.2.exit.thread ], [ %67, %75 ]
  %78 = ptrtoint ptr %.in.i.i35 to i64
  %.fca.0.insert.i23 = insertvalue [2 x i64] poison, i64 %.sroa.0.sroa.0.0.extract.trunc.i.i34, 0
  %.fca.1.insert.i24 = insertvalue [2 x i64] %.fca.0.insert.i23, i64 %78, 1
  tail call void @println([2 x i64] %.fca.1.insert.i24)
  tail call void @free(ptr noundef nonnull %.in.i.i35)
  tail call void @free(ptr noundef nonnull %6)
  tail call void @free(ptr noundef nonnull %3)
  tail call void @free(ptr noundef nonnull %0)
  ret void
}

; Function Attrs: nounwind
define noundef i32 @main(i32 %0, ptr nofree readnone captures(none) %1) local_unnamed_addr #0 {
entry:
  tail call void @matmulnested_main()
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
  %1 = load ptr, ptr @stdout_buffer, align 8, !tbaa !16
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
  store <2 x i64> <i64 8192, i64 0>, ptr %4, align 8, !tbaa !18
  %8 = getelementptr inbounds nuw i8, ptr %4, i64 24
  store i32 1, ptr %8, align 8, !tbaa !20
  %9 = tail call dereferenceable_or_null(8192) ptr @malloc(i64 noundef 8192) #10
  %10 = getelementptr inbounds nuw i8, ptr %4, i64 16
  store ptr %9, ptr %10, align 8, !tbaa !23
  %11 = icmp eq ptr %9, null
  br i1 %11, label %12, label %13

12:                                               ; preds = %7
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.23)
  unreachable

13:                                               ; preds = %7
  store ptr %4, ptr @stdout_buffer, align 8, !tbaa !16
  br label %18

14:                                               ; preds = %0
  %15 = getelementptr inbounds nuw i8, ptr %1, i64 16
  %16 = load ptr, ptr %15, align 8, !tbaa !23
  %17 = icmp eq ptr %16, null
  br i1 %17, label %28, label %18

18:                                               ; preds = %13, %14
  %19 = phi ptr [ %4, %13 ], [ %1, %14 ]
  %20 = phi ptr [ %9, %13 ], [ %16, %14 ]
  %21 = getelementptr inbounds nuw i8, ptr %19, i64 8
  %22 = load i64, ptr %21, align 8, !tbaa !24
  %23 = icmp eq i64 %22, 0
  br i1 %23, label %28, label %24

24:                                               ; preds = %18
  %25 = getelementptr inbounds nuw i8, ptr %19, i64 24
  %26 = load i32, ptr %25, align 8, !tbaa !20
  %27 = tail call i64 @"\01_write"(i32 noundef %26, ptr noundef nonnull %20, i64 noundef %22) #11
  store i64 0, ptr %21, align 8, !tbaa !24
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
  %5 = load ptr, ptr @stdout_buffer, align 8, !tbaa !16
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
  store <2 x i64> <i64 8192, i64 0>, ptr %8, align 8, !tbaa !18
  %12 = getelementptr inbounds nuw i8, ptr %8, i64 24
  store i32 1, ptr %12, align 8, !tbaa !20
  %13 = tail call dereferenceable_or_null(8192) ptr @malloc(i64 noundef 8192) #10
  %14 = getelementptr inbounds nuw i8, ptr %8, i64 16
  store ptr %13, ptr %14, align 8, !tbaa !23
  %15 = icmp eq ptr %13, null
  br i1 %15, label %16, label %17

16:                                               ; preds = %11
  tail call fastcc void @mml_panic(ptr noundef nonnull @.str.23)
  unreachable

17:                                               ; preds = %11
  store ptr %8, ptr @stdout_buffer, align 8, !tbaa !16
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
  %26 = load i64, ptr %25, align 8, !tbaa !24
  br label %.loopexit10

27:                                               ; preds = %18
  %28 = ashr exact i64 %20, 32
  %29 = getelementptr inbounds nuw i8, ptr %19, i64 8
  %30 = getelementptr inbounds nuw i8, ptr %19, i64 16
  %31 = getelementptr inbounds nuw i8, ptr %19, i64 24
  %32 = load i64, ptr %29, align 8, !tbaa !24
  br label %33

33:                                               ; preds = %27, %49
  %34 = phi i64 [ %57, %49 ], [ %32, %27 ]
  %35 = phi i64 [ %59, %49 ], [ %28, %27 ]
  %36 = phi ptr [ %58, %49 ], [ %4, %27 ]
  %37 = load i64, ptr %19, align 8, !tbaa !25
  %38 = icmp eq i64 %34, %37
  %39 = load ptr, ptr %30, align 8, !tbaa !23
  br i1 %38, label %40, label %49

40:                                               ; preds = %33
  %41 = icmp eq ptr %39, null
  %42 = icmp eq i64 %34, 0
  %43 = or i1 %42, %41
  br i1 %43, label %49, label %44

44:                                               ; preds = %40
  %45 = load i32, ptr %31, align 8, !tbaa !20
  %46 = tail call i64 @"\01_write"(i32 noundef %45, ptr noundef nonnull %39, i64 noundef %34) #11
  store i64 0, ptr %29, align 8, !tbaa !24
  %47 = load i64, ptr %19, align 8, !tbaa !25
  %48 = load ptr, ptr %30, align 8, !tbaa !23
  br label %49

49:                                               ; preds = %44, %40, %33
  %50 = phi ptr [ %48, %44 ], [ %39, %40 ], [ %39, %33 ]
  %51 = phi i64 [ 0, %44 ], [ %34, %40 ], [ %34, %33 ]
  %52 = phi i64 [ %47, %44 ], [ %34, %40 ], [ %37, %33 ]
  %53 = sub i64 %52, %51
  %54 = tail call i64 @llvm.umin.i64(i64 %35, i64 %53)
  %55 = getelementptr inbounds nuw i8, ptr %50, i64 %51
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef align 1 %55, ptr noundef align 1 %36, i64 noundef %54, i1 noundef false) #11
  %56 = load i64, ptr %29, align 8, !tbaa !24
  %57 = add i64 %56, %54
  store i64 %57, ptr %29, align 8, !tbaa !24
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
  %68 = load i64, ptr %19, align 8, !tbaa !25
  %69 = icmp eq i64 %66, %68
  %70 = load ptr, ptr %63, align 8, !tbaa !23
  br i1 %69, label %75, label %.thread

.thread:                                          ; preds = %65
  %71 = getelementptr inbounds nuw i8, ptr %70, i64 %66
  %72 = load i8, ptr %67, align 1
  store i8 %72, ptr %71, align 1
  %73 = load i64, ptr %62, align 8, !tbaa !24
  %74 = add i64 %73, 1
  store i64 %74, ptr %62, align 8, !tbaa !24
  br label %.loopexit

75:                                               ; preds = %65
  %76 = icmp eq ptr %70, null
  %77 = icmp eq i64 %66, 0
  %78 = or i1 %77, %76
  br i1 %78, label %86, label %79

79:                                               ; preds = %75
  %80 = load i32, ptr %64, align 8, !tbaa !20
  %81 = tail call i64 @"\01_write"(i32 noundef %80, ptr noundef nonnull %70, i64 noundef %66) #11
  store i64 0, ptr %62, align 8, !tbaa !24
  %82 = load i64, ptr %19, align 8, !tbaa !25
  %83 = load ptr, ptr %63, align 8, !tbaa !23
  %84 = icmp ne i64 %82, 0
  %85 = zext i1 %84 to i64
  br label %86

86:                                               ; preds = %79, %75
  %87 = phi ptr [ %83, %79 ], [ %70, %75 ]
  %88 = phi i64 [ 0, %79 ], [ %66, %75 ]
  %89 = phi i64 [ %85, %79 ], [ 0, %75 ]
  %90 = getelementptr inbounds nuw i8, ptr %87, i64 %88
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef align 1 %90, ptr noundef align 1 %67, i64 noundef %89, i1 noundef false) #11
  %91 = load i64, ptr %62, align 8, !tbaa !24
  %92 = add i64 %91, %89
  store i64 %92, ptr %62, align 8, !tbaa !24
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
  store i8 45, ptr %3, align 1, !tbaa !15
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
  store i8 %19, ptr %21, align 1, !tbaa !15
  %22 = icmp ult i32 %13, 10
  br i1 %22, label %23, label %12, !llvm.loop !26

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
  %42 = load <16 x i8>, ptr %38, align 1, !tbaa !15
  %43 = load <16 x i8>, ptr %39, align 1, !tbaa !15
  %44 = load <16 x i8>, ptr %40, align 1, !tbaa !15
  %45 = load <16 x i8>, ptr %41, align 1, !tbaa !15
  %46 = shufflevector <16 x i8> %42, <16 x i8> poison, <16 x i32> <i32 15, i32 14, i32 13, i32 12, i32 11, i32 10, i32 9, i32 8, i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %47 = shufflevector <16 x i8> %43, <16 x i8> poison, <16 x i32> <i32 15, i32 14, i32 13, i32 12, i32 11, i32 10, i32 9, i32 8, i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %48 = shufflevector <16 x i8> %44, <16 x i8> poison, <16 x i32> <i32 15, i32 14, i32 13, i32 12, i32 11, i32 10, i32 9, i32 8, i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %49 = shufflevector <16 x i8> %45, <16 x i8> poison, <16 x i32> <i32 15, i32 14, i32 13, i32 12, i32 11, i32 10, i32 9, i32 8, i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %50 = getelementptr inbounds nuw i8, ptr %9, i64 %35
  %51 = getelementptr inbounds nuw i8, ptr %50, i64 16
  %52 = getelementptr inbounds nuw i8, ptr %50, i64 32
  %53 = getelementptr inbounds nuw i8, ptr %50, i64 48
  store <16 x i8> %46, ptr %50, align 1, !tbaa !15
  store <16 x i8> %47, ptr %51, align 1, !tbaa !15
  store <16 x i8> %48, ptr %52, align 1, !tbaa !15
  store <16 x i8> %49, ptr %53, align 1, !tbaa !15
  %54 = add nuw i64 %35, 64
  %55 = icmp eq i64 %54, %33
  br i1 %55, label %56, label %34, !llvm.loop !28

56:                                               ; preds = %34
  %57 = or disjoint i64 %33, %10
  %58 = icmp eq i64 %20, %33
  br i1 %58, label %.loopexit, label %59

59:                                               ; preds = %56
  %60 = and i64 %20, 63
  %61 = and i64 %20, 56
  %62 = icmp eq i64 %61, 0
  br i1 %62, label %.preheader, label %63, !prof !29

63:                                               ; preds = %30, %59
  %64 = phi i64 [ %33, %59 ], [ 0, %30 ]
  %65 = and i64 %20, -8
  br label %66

66:                                               ; preds = %66, %63
  %67 = phi i64 [ %64, %63 ], [ %74, %66 ]
  %68 = sub i64 %14, %67
  %69 = getelementptr inbounds nuw i8, ptr %2, i64 %68
  %70 = getelementptr inbounds i8, ptr %69, i64 -7
  %71 = load <8 x i8>, ptr %70, align 1, !tbaa !15
  %72 = shufflevector <8 x i8> %71, <8 x i8> poison, <8 x i32> <i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %73 = getelementptr inbounds nuw i8, ptr %9, i64 %67
  store <8 x i8> %72, ptr %73, align 1, !tbaa !15
  %74 = add nuw i64 %67, 8
  %75 = icmp eq i64 %74, %65
  br i1 %75, label %76, label %66, !llvm.loop !30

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
  %85 = load i8, ptr %84, align 1, !tbaa !15
  %86 = add i64 %82, 1
  %87 = getelementptr inbounds nuw i8, ptr %3, i64 %82
  store i8 %85, ptr %87, align 1, !tbaa !15
  %88 = icmp eq i64 %83, 0
  br i1 %88, label %.loopexit, label %80, !llvm.loop !31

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
  store i8 0, ptr %95, align 1, !tbaa !15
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
!10 = !{!3, !3, i64 0}
!11 = distinct !{!11, !12, !13}
!12 = !{!"llvm.loop.isvectorized", i32 1}
!13 = !{!"llvm.loop.unroll.runtime.disable"}
!14 = distinct !{!14, !12, !13}
!15 = !{!4, !4, i64 0}
!16 = !{!17, !17, i64 0}
!17 = !{!"any pointer", !4, i64 0}
!18 = !{!19, !19, i64 0}
!19 = !{!"long", !4, i64 0}
!20 = !{!21, !3, i64 24}
!21 = !{!"", !19, i64 0, !19, i64 8, !22, i64 16, !3, i64 24}
!22 = !{!"p1 omnipotent char", !17, i64 0}
!23 = !{!21, !22, i64 16}
!24 = !{!21, !19, i64 8}
!25 = !{!21, !19, i64 0}
!26 = distinct !{!26, !27}
!27 = !{!"llvm.loop.mustprogress"}
!28 = distinct !{!28, !27, !12, !13}
!29 = !{!"branch_weights", i32 8, i32 56}
!30 = distinct !{!30, !27, !12, !13}
!31 = distinct !{!31, !27, !13, !12}
