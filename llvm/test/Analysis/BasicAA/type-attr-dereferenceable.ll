; RUN: opt -aa-pipeline=basic-aa -passes=aa-eval -print-all-alias-modref-info -disable-output < %s 2>&1 | FileCheck %s

; Object size of sret, byref and inalloca arguments whose dereferenceable
; bytes exceed the allocation size of their type. Such an argument may point
; into a larger object, so an access within its dereferenceable bytes does not
; show that the access lies outside the object.
; https://github.com/llvm/llvm-project/issues/249758

; The accesses overlap at byte 1 and lie within the first 4 bytes.
; CHECK-LABEL: Function: sret_deref8:
; CHECK-NEXT:  PartialAlias (off 1):	i16* %p, i8* %q
define void @sret_deref8(ptr noalias sret(i32) dereferenceable(8) %p) {
  %q = getelementptr inbounds i8, ptr %p, i64 1
  load i16, ptr %p
  load i8, ptr %q
  ret void
}

; CHECK-LABEL: Function: byref_deref8:
; CHECK-NEXT:  PartialAlias (off 1):	i16* %p, i8* %q
define void @byref_deref8(ptr noalias byref(i32) dereferenceable(8) %p) {
  %q = getelementptr inbounds i8, ptr %p, i64 1
  load i16, ptr %p
  load i8, ptr %q
  ret void
}

; CHECK-LABEL: Function: inalloca_deref8:
; CHECK-NEXT:  PartialAlias (off 1):	i16* %p, i8* %q
define void @inalloca_deref8(ptr noalias inalloca(i32) dereferenceable(8) %p) {
  %q = getelementptr inbounds i8, ptr %p, i64 1
  load i16, ptr %p
  load i8, ptr %q
  ret void
}

; byval and preallocated arguments point to a copy of exactly the type, so
; dereferenceable(8) cannot hold.
; CHECK-LABEL: Function: byval_deref8:
; CHECK-NEXT:  NoAlias:	i16* %p, i8* %q
define void @byval_deref8(ptr byval(i32) dereferenceable(8) %p) {
  %q = getelementptr inbounds i8, ptr %p, i64 1
  load i16, ptr %p
  load i8, ptr %q
  ret void
}

; CHECK-LABEL: Function: preallocated_deref8:
; CHECK-NEXT:  NoAlias:	i16* %p, i8* %q
define void @preallocated_deref8(ptr noalias preallocated(i32) dereferenceable(8) %p) {
  %q = getelementptr inbounds i8, ptr %p, i64 1
  load i16, ptr %p
  load i8, ptr %q
  ret void
}

; CHECK-LABEL: Function: sret_deref4:
; CHECK-NEXT:  PartialAlias (off 1):	i16* %p, i8* %q
define void @sret_deref4(ptr noalias sret(i32) dereferenceable(4) %p) {
  %q = getelementptr inbounds i8, ptr %p, i64 1
  load i16, ptr %p
  load i8, ptr %q
  ret void
}

; CHECK-LABEL: Function: sret_deref8_not_noalias:
; CHECK-NEXT:  PartialAlias (off 1):	i16* %p, i8* %q
define void @sret_deref8_not_noalias(ptr sret(i32) dereferenceable(8) %p) {
  %q = getelementptr inbounds i8, ptr %p, i64 1
  load i16, ptr %p
  load i8, ptr %q
  ret void
}

; An access larger than the dereferenceable bytes cannot be based on %p.
; CHECK-LABEL: Function: sret_deref8_larger_access:
; CHECK-NEXT:  NoAlias:	i128* %p, i8* %q
define void @sret_deref8_larger_access(ptr noalias sret(i32) dereferenceable(8) %p) {
  %q = getelementptr inbounds i8, ptr %p, i64 1
  load i128, ptr %p
  load i8, ptr %q
  ret void
}

; dereferenceable_or_null does not extend the object.
; CHECK-LABEL: Function: sret_deref_or_null8_larger_access:
; CHECK-NEXT:  NoAlias:	i64* %p, i8* %q
define void @sret_deref_or_null8_larger_access(ptr noalias sret(i32) dereferenceable_or_null(8) %p) {
  %q = getelementptr inbounds i8, ptr %p, i64 1
  load i64, ptr %p
  load i8, ptr %q
  ret void
}

; An access of the object size at %p overlaps every other access based on %p.
; CHECK-LABEL: Function: sret_deref8_type_size_access:
; CHECK-NEXT:  MayAlias:	i32* %p, i8* %q
define void @sret_deref8_type_size_access(ptr sret(i32) dereferenceable(8) %p, i64 %i) {
  %q = getelementptr inbounds i8, ptr %p, i64 %i
  load i32, ptr %p
  load i8, ptr %q
  ret void
}

; CHECK-LABEL: Function: sret_deref8_deref_size_access:
; CHECK-NEXT:  PartialAlias:	i64* %p, i8* %q
define void @sret_deref8_deref_size_access(ptr sret(i32) dereferenceable(8) %p, i64 %i) {
  %q = getelementptr inbounds i8, ptr %p, i64 %i
  load i64, ptr %p
  load i8, ptr %q
  ret void
}
