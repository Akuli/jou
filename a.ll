source_filename = "a.jou"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@s = private global { i32, i64, [400 x i8] } zeroinitializer
@string_literal = private global [4 x i8] c"wat\00"

define i32 @main() {
alloca:
  %i = alloca i32, align 4
  %stack_alloc = alloca { i32, i64, [400 x i8] }, align 8
  %stack_alloc7 = alloca { i32, i64, [400 x i8] }, align 8
  br label %block

block:                                            ; preds = %alloca
  store i32 0, ptr %i, align 4
  br label %block1

block1:                                           ; preds = %block3, %block
  %func_return_value = call i32 @puts(ptr @string_literal)
  %eq = icmp eq i32 %func_return_value, 123
  br i1 %eq, label %block2, label %block4

block2:                                           ; preds = %block1
  call void @llvm.memset.p0.i64(ptr %stack_alloc, i8 0, i64 ptrtoint (ptr getelementptr ({ i32, i64, [400 x i8] }, ptr null, i32 1) to i64), i1 false)
  %n = getelementptr inbounds { i32, i64, [400 x i8] }, ptr %stack_alloc, i32 0, i32 0
  %deref = load i32, ptr %i, align 4
  %add = add i32 %deref, 1
  store i32 %add, ptr %i, align 4
  store i32 %deref, ptr %n, align 4
  %deref5 = load { i32, i64, [400 x i8] }, ptr %stack_alloc, align 8
  store { i32, i64, [400 x i8] } %deref5, ptr @s, align 8
  br label %block3

block3:                                           ; preds = %block2
  br label %block1

block4:                                           ; preds = %block1
  %deref6 = load { i32, i64, [400 x i8] }, ptr @s, align 8
  store { i32, i64, [400 x i8] } %deref6, ptr %stack_alloc7, align 8
  %n8 = getelementptr inbounds { i32, i64, [400 x i8] }, ptr %stack_alloc7, i32 0, i32 0
  %deref9 = load i32, ptr %n8, align 4
  ret i32 %deref9

block10:                                          ; No predecessors!
  unreachable
}

declare i32 @puts(ptr)

; Function Attrs: nocallback nofree nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr nocapture writeonly, i8, i64, i1 immarg) #0

attributes #0 = { nocallback nofree nounwind willreturn memory(argmem: write) }
