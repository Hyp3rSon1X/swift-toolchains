; SC-0058 reproducer: the LLVM module of a Swift Testing test (an async throws test with a local async throws helper that calls a
; throwing closure, awaits and then uses try #require), dumped by swift-frontend -O for arm64-apple-macos26.0 right before the
; SimplifyCFG run that sinks a store to the swifterror slot into a phi (-Xllvm -print-before=simplifycfg -print-module-scope).
; Textual IR drops use-list order: the uselistorder line in the crashing function restores the predecessor order of the error
; exit block that makes canSinkInstructions form the phi. "probe-stack"/"stack-probe-size" attributes were removed (Xcode-only).
; Stock 6.4 LLVM: SIGSEGV in CoroSplit (emitSetAndGetSwiftErrorValueAround). With llvm/llvm-project#217372: compiles.
; ModuleID = '/dev/null'
source_filename = "/dev/null"
target datalayout = "e-m:o-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-n32:64-S128-Fn32"
target triple = "arm64-apple-macosx26.0.0"

%Ts6UInt32V = type <{ i32 }>
%TSu = type <{ i64 }>
%swift.type = type { i64 }
%swift.async_func_pointer = type <{ i32, i32 }>
%swift.protocol = type { ptr, ptr, ptr, ptr, ptr, ptr, ptr, ptr, i32, i32, i32, i32, i32, i32 }
%swift.method_descriptor = type { i32, i32 }
%objc_class = type { ptr, ptr, ptr, ptr, ptr }
%swift.opaque = type opaque
%swift.type_descriptor = type opaque
%swift.full_existential_type = type { ptr, %swift.type }
%struct._SwiftEmptyArrayStorage = type { %struct.HeapObject, %struct._SwiftArrayBodyStorage }
%struct.HeapObject = type { ptr, %struct.InlineRefCountsPlaceholder }
%struct.InlineRefCountsPlaceholder = type { i64 }
%struct._SwiftArrayBodyStorage = type { i64, i64 }
%swift.protocol_conformance_descriptor = type { i32, i32, i32, i32 }
%swift.full_boxmetadata = type { ptr, ptr, %swift.type, i32, ptr }
%swift.vwtable = type { ptr, ptr, ptr, ptr, ptr, ptr, ptr, ptr, i64, i64, i32, i32 }
%swift.type_metadata_record = type { i32 }
%TSS = type <{ %Ts11_StringGutsV }>
%Ts11_StringGutsV = type <{ %Ts13_StringObjectV }>
%Ts13_StringObjectV = type <{ %Ts6UInt64V, ptr }>
%Ts6UInt64V = type <{ i64 }>
%TSi = type <{ i64 }>
%swift.metadata_response = type { ptr, i64 }
%T4null6WindowV = type <{ %TSi }>
%Ts10ArraySliceVy4null6WindowVGSg = type <{ [32 x i8] }>
%swift.serial_executor_task_option = type { %swift.task_option, %swift.executor }
%swift.task_option = type { i64, ptr }
%swift.executor = type { i64, i64 }
%swift.async_task_and_context = type { ptr, ptr }
%T4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLCyAA6WindowVG = type <{ %swift.refcounted, %T2os21OSAllocatedUnfairLockVySay4null6WindowVGG, %T2os21OSAllocatedUnfairLockVyScTyyts5NeverOGSgG }>
%swift.refcounted = type { ptr, i64 }
%T2os21OSAllocatedUnfairLockVySay4null6WindowVGG = type <{ ptr }>
%T2os21OSAllocatedUnfairLockVyScTyyts5NeverOGSgG = type <{ ptr }>

@"$s4null52$s4null10ShapeTests5SuitefMp_17testContentRecordfMu_33_33B5CAB58C018CD4C6535CC4D1011521LLs6UInt32V4kind_AE9reserved1SbSv_S2VSgSutXC8accessorSu7contextSu9reserved2tvp" = internal constant <{ %Ts6UInt32V, %Ts6UInt32V, ptr, %TSu, %TSu }> <{ %Ts6UInt32V <{ i32 1952805748 }>, %Ts6UInt32V zeroinitializer, ptr @"$s4null52$s4null10ShapeTests5SuitefMp_17testContentRecordfMu_33_33B5CAB58C018CD4C6535CC4D1011521LLs6UInt32V4kind_AE9reserved1SbSv_S2VSgSutXC8accessorSu7contextSu9reserved2tvpfiSbSv_SVAHSutcfU_To", %TSu <{ i64 1 }>, %TSu zeroinitializer }>, section "__DATA_CONST,__swift5_tests", align 8
@"$s4null10ShapeTestsV09$s4null10bC55V5shape4TestfMp_33testContentRecord51037c1b14198448fMu_33_33B5CAB58C018CD4C6535CC4D1011521LLs6UInt32V4kind_AG9reserved1SbSv_S2VSgSutXC8accessorSu7contextSu9reserved2tvpZ" = internal constant <{ %Ts6UInt32V, %Ts6UInt32V, ptr, %TSu, %TSu }> <{ %Ts6UInt32V <{ i32 1952805748 }>, %Ts6UInt32V zeroinitializer, ptr @"$s4null10ShapeTestsV09$s4null10bC55V5shape4TestfMp_33testContentRecord51037c1b14198448fMu_33_33B5CAB58C018CD4C6535CC4D1011521LLs6UInt32V4kind_AG9reserved1SbSv_S2VSgSutXC8accessorSu7contextSu9reserved2tvpZfiSbSv_SVAJSutcfU_To", %TSu zeroinitializer, %TSu zeroinitializer }>, section "__DATA_CONST,__swift5_tests", align 8
@"$sSiN" = external global %swift.type, align 8
@"$sSis23CustomStringConvertiblesWP" = external global ptr, align 8
@"$s4null10ShapeTestsV5shapeyyYaKFTu" = hidden global %swift.async_func_pointer <{ i32 trunc (i64 sub (i64 ptrtoint (ptr @"$s4null10ShapeTestsV5shapeyyYaKF" to i64), i64 ptrtoint (ptr @"$s4null10ShapeTestsV5shapeyyYaKFTu" to i64)) to i32), i32 16 }>, section "__TEXT,__const", no_sanitize_address, align 8
@"$s4null10ShapeTestsV5shapeyyYaKFTf4d_nTu" = linkonce_odr hidden global %swift.async_func_pointer <{ i32 trunc (i64 sub (i64 ptrtoint (ptr @"$s4null10ShapeTestsV5shapeyyYaKFTf4d_n" to i64), i64 ptrtoint (ptr @"$s4null10ShapeTestsV5shapeyyYaKFTf4d_nTu" to i64)) to i32), i32 16 }>, section "__TEXT,__const", no_sanitize_address, align 8
@"$ss23CustomStringConvertibleMp" = external global %swift.protocol, align 4
@"got.$ss23CustomStringConvertibleMp" = private unnamed_addr constant ptr @"$ss23CustomStringConvertibleMp"
@"$ss23CustomStringConvertibleP11descriptionSSvgTq" = external global %swift.method_descriptor, align 4
@"got.$ss23CustomStringConvertibleP11descriptionSSvgTq" = private unnamed_addr constant ptr @"$ss23CustomStringConvertibleP11descriptionSSvgTq"
@"$s4null6WindowVs23CustomStringConvertibleAAMcMK" = internal global [16 x ptr] zeroinitializer
@"$s4null6WindowVs23CustomStringConvertibleAAMc" = hidden constant { i32, i32, i32, i32, i32, i32, i32, i16, i16, i32, i32 } { i32 add (i32 trunc (i64 sub (i64 ptrtoint (ptr @"got.$ss23CustomStringConvertibleMp" to i64), i64 ptrtoint (ptr @"$s4null6WindowVs23CustomStringConvertibleAAMc" to i64)) to i32), i32 1), i32 trunc (i64 sub (i64 ptrtoint (ptr @"$s4null6WindowVMn" to i64), i64 ptrtoint (ptr getelementptr inbounds ({ i32, i32, i32, i32, i32, i32, i32, i16, i16, i32, i32 }, ptr @"$s4null6WindowVs23CustomStringConvertibleAAMc", i32 0, i32 1) to i64)) to i32), i32 0, i32 196608, i32 1, i32 add (i32 trunc (i64 sub (i64 ptrtoint (ptr @"got.$ss23CustomStringConvertibleP11descriptionSSvgTq" to i64), i64 ptrtoint (ptr getelementptr inbounds ({ i32, i32, i32, i32, i32, i32, i32, i16, i16, i32, i32 }, ptr @"$s4null6WindowVs23CustomStringConvertibleAAMc", i32 0, i32 5) to i64)) to i32), i32 1), i32 trunc (i64 sub (i64 ptrtoint (ptr @"$s4null6WindowVs23CustomStringConvertibleAAsADP11descriptionSSvgTW" to i64), i64 ptrtoint (ptr getelementptr inbounds ({ i32, i32, i32, i32, i32, i32, i32, i16, i16, i32, i32 }, ptr @"$s4null6WindowVs23CustomStringConvertibleAAMc", i32 0, i32 6) to i64)) to i32), i16 0, i16 1, i32 0, i32 trunc (i64 sub (i64 ptrtoint (ptr @"$s4null6WindowVs23CustomStringConvertibleAAMcMK" to i64), i64 ptrtoint (ptr getelementptr inbounds ({ i32, i32, i32, i32, i32, i32, i32, i16, i16, i32, i32 }, ptr @"$s4null6WindowVs23CustomStringConvertibleAAMc", i32 0, i32 10) to i64)) to i32) }, section "__TEXT,__const", no_sanitize_address, align 4
@"$sScAMp" = external global %swift.protocol, align 4
@"got.$sScAMp" = private unnamed_addr constant ptr @"$sScAMp"
@"$sScA15unownedExecutorScevgTq" = external global %swift.method_descriptor, align 4
@"got.$sScA15unownedExecutorScevgTq" = private unnamed_addr constant ptr @"$sScA15unownedExecutorScevgTq"
@"$s4null8RegistryCScAAAMcMK" = internal global [16 x ptr] zeroinitializer
@"$s4null8RegistryCScAAAMc" = hidden constant { i32, i32, i32, i32, i32, i32, i32, i16, i16, i32, i32 } { i32 add (i32 trunc (i64 sub (i64 ptrtoint (ptr @"got.$sScAMp" to i64), i64 ptrtoint (ptr @"$s4null8RegistryCScAAAMc" to i64)) to i32), i32 1), i32 trunc (i64 sub (i64 ptrtoint (ptr @"$s4null8RegistryCMn" to i64), i64 ptrtoint (ptr getelementptr inbounds ({ i32, i32, i32, i32, i32, i32, i32, i16, i16, i32, i32 }, ptr @"$s4null8RegistryCScAAAMc", i32 0, i32 1) to i64)) to i32), i32 0, i32 196608, i32 1, i32 add (i32 trunc (i64 sub (i64 ptrtoint (ptr @"got.$sScA15unownedExecutorScevgTq" to i64), i64 ptrtoint (ptr getelementptr inbounds ({ i32, i32, i32, i32, i32, i32, i32, i16, i16, i32, i32 }, ptr @"$s4null8RegistryCScAAAMc", i32 0, i32 5) to i64)) to i32), i32 1), i32 trunc (i64 sub (i64 ptrtoint (ptr @"$s4null8RegistryCScAAAScA15unownedExecutorScevgTW" to i64), i64 ptrtoint (ptr getelementptr inbounds ({ i32, i32, i32, i32, i32, i32, i32, i16, i16, i32, i32 }, ptr @"$s4null8RegistryCScAAAMc", i32 0, i32 6) to i64)) to i32), i16 0, i16 1, i32 0, i32 trunc (i64 sub (i64 ptrtoint (ptr @"$s4null8RegistryCScAAAMcMK" to i64), i64 ptrtoint (ptr getelementptr inbounds ({ i32, i32, i32, i32, i32, i32, i32, i16, i16, i32, i32 }, ptr @"$s4null8RegistryCScAAAMc", i32 0, i32 10) to i64)) to i32) }, section "__TEXT,__const", no_sanitize_address, align 4
@"$sBi64_WV" = external global ptr, align 8
@.str.4.null = private constant [5 x i8] c"null\00"
@"$s4nullMXM" = linkonce_odr hidden constant <{ i32, i32, i32 }> <{ i32 0, i32 0, i32 trunc (i64 sub (i64 ptrtoint (ptr @.str.4.null to i64), i64 ptrtoint (ptr getelementptr inbounds (<{ i32, i32, i32 }>, ptr @"$s4nullMXM", i32 0, i32 2) to i64)) to i32) }>, section "__TEXT,__constg_swiftt", align 4
@.str.6.Window = private constant [7 x i8] c"Window\00"
@"$s4null6WindowVMn" = hidden constant <{ i32, i32, i32, i32, i32, i32, i32 }> <{ i32 81, i32 trunc (i64 sub (i64 ptrtoint (ptr @"$s4nullMXM" to i64), i64 ptrtoint (ptr getelementptr inbounds (<{ i32, i32, i32, i32, i32, i32, i32 }>, ptr @"$s4null6WindowVMn", i32 0, i32 1) to i64)) to i32), i32 trunc (i64 sub (i64 ptrtoint (ptr @.str.6.Window to i64), i64 ptrtoint (ptr getelementptr inbounds (<{ i32, i32, i32, i32, i32, i32, i32 }>, ptr @"$s4null6WindowVMn", i32 0, i32 2) to i64)) to i32), i32 trunc (i64 sub (i64 ptrtoint (ptr @"$s4null6WindowVMa" to i64), i64 ptrtoint (ptr getelementptr inbounds (<{ i32, i32, i32, i32, i32, i32, i32 }>, ptr @"$s4null6WindowVMn", i32 0, i32 3) to i64)) to i32), i32 trunc (i64 sub (i64 ptrtoint (ptr @"$s4null6WindowVMF" to i64), i64 ptrtoint (ptr getelementptr inbounds (<{ i32, i32, i32, i32, i32, i32, i32 }>, ptr @"$s4null6WindowVMn", i32 0, i32 4) to i64)) to i32), i32 1, i32 2 }>, section "__TEXT,__constg_swiftt", align 4
@"$s4null6WindowVMf" = internal constant <{ ptr, ptr, i64, ptr, i32, [4 x i8] }> <{ ptr null, ptr @"$sBi64_WV", i64 512, ptr @"$s4null6WindowVMn", i32 0, [4 x i8] zeroinitializer }>, align 8
@"symbolic _____ 4null6WindowV" = linkonce_odr hidden constant <{ i8, i32, i8 }> <{ i8 1, i32 trunc (i64 sub (i64 ptrtoint (ptr @"$s4null6WindowVMn" to i64), i64 ptrtoint (ptr getelementptr inbounds (<{ i8, i32, i8 }>, ptr @"symbolic _____ 4null6WindowV", i32 0, i32 1) to i64)) to i32), i8 0 }>, section "__TEXT,__swift5_typeref, regular", no_sanitize_address, align 2
@"symbolic Si" = linkonce_odr hidden constant <{ [2 x i8], i8 }> <{ [2 x i8] c"Si", i8 0 }>, section "__TEXT,__swift5_typeref, regular", no_sanitize_address, align 2
@0 = private constant [2 x i8] c"n\00", section "__TEXT,__swift5_reflstr, regular", no_sanitize_address
@"$s4null6WindowVMF" = internal constant { i32, i32, i16, i16, i32, i32, i32, i32 } { i32 trunc (i64 sub (i64 ptrtoint (ptr @"symbolic _____ 4null6WindowV" to i64), i64 ptrtoint (ptr @"$s4null6WindowVMF" to i64)) to i32), i32 0, i16 0, i16 12, i32 1, i32 0, i32 trunc (i64 sub (i64 ptrtoint (ptr @"symbolic Si" to i64), i64 ptrtoint (ptr getelementptr inbounds ({ i32, i32, i16, i16, i32, i32, i32, i32 }, ptr @"$s4null6WindowVMF", i32 0, i32 6) to i64)) to i32), i32 trunc (i64 sub (i64 ptrtoint (ptr @0 to i64), i64 ptrtoint (ptr getelementptr inbounds ({ i32, i32, i16, i16, i32, i32, i32, i32 }, ptr @"$s4null6WindowVMF", i32 0, i32 7) to i64)) to i32) }, section "__TEXT,__swift5_fieldmd, regular", no_sanitize_address, align 4
@"$sBoWV" = external global ptr, align 8
@"$s4null8RegistryCMm" = hidden global %objc_class { ptr @"OBJC_METACLASS_$__TtCs12_SwiftObject", ptr @"OBJC_METACLASS_$__TtCs12_SwiftObject", ptr @_objc_empty_cache, ptr null, ptr @_METACLASS_DATA__TtC4null8Registry }, align 8
@"OBJC_CLASS_$__TtCs12_SwiftObject" = external global %objc_class, align 8
@_objc_empty_cache = external global %swift.opaque
@"OBJC_METACLASS_$__TtCs12_SwiftObject" = external global %objc_class, align 8
@.str.18._TtC4null8Registry = private unnamed_addr constant [19 x i8] c"_TtC4null8Registry\00", section "__TEXT,__objc_classname,cstring_literals"
@_METACLASS_DATA__TtC4null8Registry = internal constant { i32, i32, i32, i32, ptr, ptr, ptr, ptr, ptr, ptr, ptr } { i32 1153, i32 40, i32 40, i32 0, ptr null, ptr @.str.18._TtC4null8Registry, ptr null, ptr null, ptr null, ptr null, ptr null }, section "__DATA, __objc_const", align 8
@".str.13.$defaultActor" = private unnamed_addr constant [14 x i8] c"$defaultActor\00", section "__TEXT,__objc_methname,cstring_literals"
@.str.0. = private unnamed_addr constant [1 x i8] zeroinitializer, section "__TEXT,__objc_methtype,cstring_literals"
@_IVARS__TtC4null8Registry = internal constant { i32, i32, [1 x { ptr, ptr, ptr, i32, i32 }] } { i32 32, i32 1, [1 x { ptr, ptr, ptr, i32, i32 }] [{ ptr, ptr, ptr, i32, i32 } { ptr null, ptr @".str.13.$defaultActor", ptr @.str.0., i32 4, i32 96 }] }, section "__DATA, __objc_const", align 8
@_DATA__TtC4null8Registry = internal constant { i32, i32, i32, i32, ptr, ptr, ptr, ptr, ptr, ptr, ptr } { i32 1152, i32 16, i32 112, i32 0, ptr null, ptr @.str.18._TtC4null8Registry, ptr null, ptr null, ptr @_IVARS__TtC4null8Registry, ptr null, ptr null }, section "__DATA, __objc_const", align 8
@.str.8.Registry = private constant [9 x i8] c"Registry\00"
@"$s4null8RegistryCMn" = hidden constant <{ i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, %swift.method_descriptor, %swift.method_descriptor, %swift.method_descriptor }> <{ i32 -2122317744, i32 trunc (i64 sub (i64 ptrtoint (ptr @"$s4nullMXM" to i64), i64 ptrtoint (ptr getelementptr inbounds (<{ i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, %swift.method_descriptor, %swift.method_descriptor, %swift.method_descriptor }>, ptr @"$s4null8RegistryCMn", i32 0, i32 1) to i64)) to i32), i32 trunc (i64 sub (i64 ptrtoint (ptr @.str.8.Registry to i64), i64 ptrtoint (ptr getelementptr inbounds (<{ i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, %swift.method_descriptor, %swift.method_descriptor, %swift.method_descriptor }>, ptr @"$s4null8RegistryCMn", i32 0, i32 2) to i64)) to i32), i32 trunc (i64 sub (i64 ptrtoint (ptr @"$s4null8RegistryCMa" to i64), i64 ptrtoint (ptr getelementptr inbounds (<{ i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, %swift.method_descriptor, %swift.method_descriptor, %swift.method_descriptor }>, ptr @"$s4null8RegistryCMn", i32 0, i32 3) to i64)) to i32), i32 trunc (i64 sub (i64 ptrtoint (ptr @"$s4null8RegistryCMF" to i64), i64 ptrtoint (ptr getelementptr inbounds (<{ i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, %swift.method_descriptor, %swift.method_descriptor, %swift.method_descriptor }>, ptr @"$s4null8RegistryCMn", i32 0, i32 4) to i64)) to i32), i32 0, i32 3, i32 14, i32 4, i32 1, i32 10, i32 11, i32 3, %swift.method_descriptor { i32 1, i32 trunc (i64 sub (i64 ptrtoint (ptr @"$s4null8RegistryCACycfC" to i64), i64 ptrtoint (ptr getelementptr inbounds (<{ i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, %swift.method_descriptor, %swift.method_descriptor, %swift.method_descriptor }>, ptr @"$s4null8RegistryCMn", i32 0, i32 13, i32 1) to i64)) to i32) }, %swift.method_descriptor { i32 16, i32 trunc (i64 sub (i64 ptrtoint (ptr @"$s4null8RegistryC15subscriberCount7forPathSiSS_tF" to i64), i64 ptrtoint (ptr getelementptr inbounds (<{ i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, %swift.method_descriptor, %swift.method_descriptor, %swift.method_descriptor }>, ptr @"$s4null8RegistryCMn", i32 0, i32 14, i32 1) to i64)) to i32) }, %swift.method_descriptor { i32 16, i32 trunc (i64 sub (i64 ptrtoint (ptr @"$s4null8RegistryC7stopAllyyF" to i64), i64 ptrtoint (ptr getelementptr inbounds (<{ i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, %swift.method_descriptor, %swift.method_descriptor, %swift.method_descriptor }>, ptr @"$s4null8RegistryCMn", i32 0, i32 15, i32 1) to i64)) to i32) } }>, section "__TEXT,__constg_swiftt", align 4
@"$s4null8RegistryCMf" = internal global <{ ptr, ptr, ptr, i64, ptr, ptr, ptr, ptr, i32, i32, i32, i16, i16, i32, i32, ptr, ptr, i64, ptr, ptr, ptr }> <{ ptr null, ptr @"$s4null8RegistryCfD", ptr @"$sBoWV", i64 ptrtoint (ptr @"$s4null8RegistryCMm" to i64), ptr @"OBJC_CLASS_$__TtCs12_SwiftObject", ptr @_objc_empty_cache, ptr null, ptr getelementptr (i8, ptr @_DATA__TtC4null8Registry, i64 2), i32 2, i32 0, i32 112, i16 15, i16 0, i32 136, i32 24, ptr @"$s4null8RegistryCMn", ptr null, i64 16, ptr @"$s4null8RegistryCACycfC", ptr @"$s4null8RegistryC15subscriberCount7forPathSiSS_tF", ptr @"$s4null8RegistryC7stopAllyyF" }>, align 8
@"symbolic _____ 4null8RegistryC" = linkonce_odr hidden constant <{ i8, i32, i8 }> <{ i8 1, i32 trunc (i64 sub (i64 ptrtoint (ptr @"$s4null8RegistryCMn" to i64), i64 ptrtoint (ptr getelementptr inbounds (<{ i8, i32, i8 }>, ptr @"symbolic _____ 4null8RegistryC", i32 0, i32 1) to i64)) to i32), i8 0 }>, section "__TEXT,__swift5_typeref, regular", no_sanitize_address, align 2
@"symbolic BD" = linkonce_odr hidden constant <{ [2 x i8], i8 }> <{ [2 x i8] c"BD", i8 0 }>, section "__TEXT,__swift5_typeref, regular", no_sanitize_address, align 2
@1 = private constant [14 x i8] c"$defaultActor\00", section "__TEXT,__swift5_reflstr, regular", no_sanitize_address
@"$s4null8RegistryCMF" = internal constant { i32, i32, i16, i16, i32, i32, i32, i32 } { i32 trunc (i64 sub (i64 ptrtoint (ptr @"symbolic _____ 4null8RegistryC" to i64), i64 ptrtoint (ptr @"$s4null8RegistryCMF" to i64)) to i32), i32 0, i16 1, i16 12, i32 1, i32 6, i32 trunc (i64 sub (i64 ptrtoint (ptr @"symbolic BD" to i64), i64 ptrtoint (ptr getelementptr inbounds ({ i32, i32, i16, i16, i32, i32, i32, i32 }, ptr @"$s4null8RegistryCMF", i32 0, i32 6) to i64)) to i32), i32 trunc (i64 sub (i64 ptrtoint (ptr @1 to i64), i64 ptrtoint (ptr getelementptr inbounds ({ i32, i32, i16, i16, i32, i32, i32, i32 }, ptr @"$s4null8RegistryCMF", i32 0, i32 7) to i64)) to i32) }, section "__TEXT,__swift5_fieldmd, regular", no_sanitize_address, align 4
@"$sytWV" = external global ptr, align 8
@.str.10.ShapeTests = private constant [11 x i8] c"ShapeTests\00"
@"$s4null10ShapeTestsVMn" = hidden constant <{ i32, i32, i32, i32, i32, i32, i32 }> <{ i32 81, i32 trunc (i64 sub (i64 ptrtoint (ptr @"$s4nullMXM" to i64), i64 ptrtoint (ptr getelementptr inbounds (<{ i32, i32, i32, i32, i32, i32, i32 }>, ptr @"$s4null10ShapeTestsVMn", i32 0, i32 1) to i64)) to i32), i32 trunc (i64 sub (i64 ptrtoint (ptr @.str.10.ShapeTests to i64), i64 ptrtoint (ptr getelementptr inbounds (<{ i32, i32, i32, i32, i32, i32, i32 }>, ptr @"$s4null10ShapeTestsVMn", i32 0, i32 2) to i64)) to i32), i32 trunc (i64 sub (i64 ptrtoint (ptr @"$s4null10ShapeTestsVMa" to i64), i64 ptrtoint (ptr getelementptr inbounds (<{ i32, i32, i32, i32, i32, i32, i32 }>, ptr @"$s4null10ShapeTestsVMn", i32 0, i32 3) to i64)) to i32), i32 trunc (i64 sub (i64 ptrtoint (ptr @"$s4null10ShapeTestsVMF" to i64), i64 ptrtoint (ptr getelementptr inbounds (<{ i32, i32, i32, i32, i32, i32, i32 }>, ptr @"$s4null10ShapeTestsVMn", i32 0, i32 4) to i64)) to i32), i32 0, i32 2 }>, section "__TEXT,__constg_swiftt", align 4
@"$s4null10ShapeTestsVMf" = internal constant <{ ptr, ptr, i64, ptr }> <{ ptr null, ptr @"$sytWV", i64 512, ptr @"$s4null10ShapeTestsVMn" }>, align 8
@"symbolic _____ 4null10ShapeTestsV" = linkonce_odr hidden constant <{ i8, i32, i8 }> <{ i8 1, i32 trunc (i64 sub (i64 ptrtoint (ptr @"$s4null10ShapeTestsVMn" to i64), i64 ptrtoint (ptr getelementptr inbounds (<{ i8, i32, i8 }>, ptr @"symbolic _____ 4null10ShapeTestsV", i32 0, i32 1) to i64)) to i32), i8 0 }>, section "__TEXT,__swift5_typeref, regular", no_sanitize_address, align 2
@"$s4null10ShapeTestsVMF" = internal constant { i32, i32, i16, i16, i32 } { i32 trunc (i64 sub (i64 ptrtoint (ptr @"symbolic _____ 4null10ShapeTestsV" to i64), i64 ptrtoint (ptr @"$s4null10ShapeTestsVMF" to i64)) to i32), i32 0, i16 0, i16 12, i32 0 }, section "__TEXT,__swift5_fieldmd, regular", no_sanitize_address, align 4
@"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLC8received2os21OSAllocatedUnfairLockVySayxGGvpWvd" = internal constant i64 16, align 8
@"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLC4task2os21OSAllocatedUnfairLockVyScTyyts5NeverOGSgGvpWvd" = internal constant i64 24, align 8
@.str.8.received = private unnamed_addr constant [9 x i8] c"received\00", section "__TEXT,__objc_methname,cstring_literals"
@.str.4.task = private unnamed_addr constant [5 x i8] c"task\00", section "__TEXT,__objc_methname,cstring_literals"
@_IVARS__TtC4nullP33_33B5CAB58C018CD4C6535CC4D10115215Probe = internal constant { i32, i32, [2 x { ptr, ptr, ptr, i32, i32 }] } { i32 32, i32 2, [2 x { ptr, ptr, ptr, i32, i32 }] [{ ptr, ptr, ptr, i32, i32 } { ptr @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLC8received2os21OSAllocatedUnfairLockVySayxGGvpWvd", ptr @.str.8.received, ptr @.str.0., i32 3, i32 8 }, { ptr, ptr, ptr, i32, i32 } { ptr @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLC4task2os21OSAllocatedUnfairLockVyScTyyts5NeverOGSgGvpWvd", ptr @.str.4.task, ptr @.str.0., i32 3, i32 8 }] }, section "__DATA, __objc_const", align 8
@2 = internal constant <{ ptr, ptr, ptr, ptr, i64, { i32, i32, i32, i32, ptr, ptr, ptr, ptr, ptr, ptr, ptr }, { i32, i32, i32, i32, ptr, ptr, ptr, ptr, ptr, ptr, ptr } }> <{ ptr @"OBJC_METACLASS_$__TtCs12_SwiftObject", ptr null, ptr @_objc_empty_cache, ptr null, i64 0, { i32, i32, i32, i32, ptr, ptr, ptr, ptr, ptr, ptr, ptr } { i32 128, i32 16, i32 32, i32 0, ptr null, ptr null, ptr null, ptr null, ptr @_IVARS__TtC4nullP33_33B5CAB58C018CD4C6535CC4D10115215Probe, ptr null, ptr null }, { i32, i32, i32, i32, ptr, ptr, ptr, ptr, ptr, ptr, ptr } { i32 129, i32 40, i32 40, i32 0, ptr null, ptr null, ptr null, ptr null, ptr null, ptr null, ptr null } }>, align 8
@"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLCMXX" = linkonce_odr hidden constant <{ i32, i32, i16, i16, i16, i16, i8, i8, i8, i8 }> <{ i32 194, i32 trunc (i64 sub (i64 ptrtoint (ptr @"$s4nullMXM" to i64), i64 ptrtoint (ptr getelementptr inbounds (<{ i32, i32, i16, i16, i16, i16, i8, i8, i8, i8 }>, ptr @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLCMXX", i32 0, i32 1) to i64)) to i32), i16 1, i16 0, i16 1, i16 0, i8 -128, i8 0, i8 0, i8 0 }>, section "__TEXT,__constg_swiftt", align 4
@.str.5.Probe = private constant [6 x i8] c"Probe\00"
@"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLCMI" = internal global [16 x ptr] zeroinitializer, align 8
@"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLCMn" = internal constant <{ i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i16, i16, i16, i16, i8, i8, i8, i8, i32, i32, %swift.method_descriptor }> <{ i32 -2147483440, i32 trunc (i64 sub (i64 ptrtoint (ptr @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLCMXX" to i64), i64 ptrtoint (ptr getelementptr inbounds (<{ i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i16, i16, i16, i16, i8, i8, i8, i8, i32, i32, %swift.method_descriptor }>, ptr @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLCMn", i32 0, i32 1) to i64)) to i32), i32 trunc (i64 sub (i64 ptrtoint (ptr @.str.5.Probe to i64), i64 ptrtoint (ptr getelementptr inbounds (<{ i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i16, i16, i16, i16, i8, i8, i8, i8, i32, i32, %swift.method_descriptor }>, ptr @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLCMn", i32 0, i32 2) to i64)) to i32), i32 trunc (i64 sub (i64 ptrtoint (ptr @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLCMa" to i64), i64 ptrtoint (ptr getelementptr inbounds (<{ i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i16, i16, i16, i16, i8, i8, i8, i8, i32, i32, %swift.method_descriptor }>, ptr @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLCMn", i32 0, i32 3) to i64)) to i32), i32 trunc (i64 sub (i64 ptrtoint (ptr @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLCMF" to i64), i64 ptrtoint (ptr getelementptr inbounds (<{ i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i16, i16, i16, i16, i8, i8, i8, i8, i32, i32, %swift.method_descriptor }>, ptr @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLCMn", i32 0, i32 4) to i64)) to i32), i32 0, i32 3, i32 14, i32 4, i32 2, i32 11, i32 trunc (i64 sub (i64 ptrtoint (ptr @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLCMI" to i64), i64 ptrtoint (ptr getelementptr inbounds (<{ i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i16, i16, i16, i16, i8, i8, i8, i8, i32, i32, %swift.method_descriptor }>, ptr @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLCMn", i32 0, i32 11) to i64)) to i32), i32 trunc (i64 sub (i64 ptrtoint (ptr @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLCMP" to i64), i64 ptrtoint (ptr getelementptr inbounds (<{ i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i16, i16, i16, i16, i8, i8, i8, i8, i32, i32, %swift.method_descriptor }>, ptr @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLCMn", i32 0, i32 12) to i64)) to i32), i16 1, i16 0, i16 1, i16 0, i8 -128, i8 0, i8 0, i8 0, i32 13, i32 1, %swift.method_descriptor { i32 1, i32 0 } }>, section "__TEXT,__constg_swiftt", align 4
@"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLCMP" = internal constant <{ i32, i32, i32, i32, i32, i32, i16, i16, i16, i16, i32, i16, i16 }> <{ i32 trunc (i64 sub (i64 ptrtoint (ptr @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLCMi" to i64), i64 ptrtoint (ptr @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLCMP" to i64)) to i32), i32 trunc (i64 sub (i64 ptrtoint (ptr @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLCMr" to i64), i64 ptrtoint (ptr getelementptr inbounds (<{ i32, i32, i32, i32, i32, i32, i16, i16, i16, i16, i32, i16, i16 }>, ptr @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLCMP", i32 0, i32 1) to i64)) to i32), i32 1, i32 trunc (i64 sub (i64 ptrtoint (ptr @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLCfD" to i64), i64 ptrtoint (ptr getelementptr inbounds (<{ i32, i32, i32, i32, i32, i32, i16, i16, i16, i16, i32, i16, i16 }>, ptr @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLCMP", i32 0, i32 3) to i64)) to i32), i32 0, i32 2, i16 5, i16 0, i16 14, i16 0, i32 trunc (i64 sub (i64 ptrtoint (ptr @2 to i64), i64 ptrtoint (ptr getelementptr inbounds (<{ i32, i32, i32, i32, i32, i32, i16, i16, i16, i16, i32, i16, i16 }>, ptr @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLCMP", i32 0, i32 10) to i64)) to i32), i16 0, i16 23 }>, align 8
@"symbolic _____ 4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLC" = linkonce_odr hidden constant <{ i8, i32, i8 }> <{ i8 1, i32 trunc (i64 sub (i64 ptrtoint (ptr @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLCMn" to i64), i64 ptrtoint (ptr getelementptr inbounds (<{ i8, i32, i8 }>, ptr @"symbolic _____ 4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLC", i32 0, i32 1) to i64)) to i32), i8 0 }>, section "__TEXT,__swift5_typeref, regular", no_sanitize_address, align 2
@"$s2os21OSAllocatedUnfairLockVMn" = external global %swift.type_descriptor, align 4
@"got.$s2os21OSAllocatedUnfairLockVMn" = private unnamed_addr constant ptr @"$s2os21OSAllocatedUnfairLockVMn"
@"symbolic _____ySayxGG 2os21OSAllocatedUnfairLockV" = linkonce_odr hidden constant <{ i8, i32, [7 x i8], i8 }> <{ i8 2, i32 trunc (i64 sub (i64 ptrtoint (ptr @"got.$s2os21OSAllocatedUnfairLockVMn" to i64), i64 ptrtoint (ptr getelementptr inbounds (<{ i8, i32, [7 x i8], i8 }>, ptr @"symbolic _____ySayxGG 2os21OSAllocatedUnfairLockV", i32 0, i32 1) to i64)) to i32), [7 x i8] c"ySayxGG", i8 0 }>, section "__TEXT,__swift5_typeref, regular", no_sanitize_address, align 2
@3 = private constant [9 x i8] c"received\00", section "__TEXT,__swift5_reflstr, regular", no_sanitize_address
@"$ss5NeverOMn" = external global %swift.type_descriptor, align 4
@"got.$ss5NeverOMn" = private unnamed_addr constant ptr @"$ss5NeverOMn"
@"symbolic _____yScTyyt_____GSgG 2os21OSAllocatedUnfairLockV s5NeverO" = linkonce_odr hidden constant <{ i8, i32, [7 x i8], i8, i32, [4 x i8], i8 }> <{ i8 2, i32 trunc (i64 sub (i64 ptrtoint (ptr @"got.$s2os21OSAllocatedUnfairLockVMn" to i64), i64 ptrtoint (ptr getelementptr inbounds (<{ i8, i32, [7 x i8], i8, i32, [4 x i8], i8 }>, ptr @"symbolic _____yScTyyt_____GSgG 2os21OSAllocatedUnfairLockV s5NeverO", i32 0, i32 1) to i64)) to i32), [7 x i8] c"yScTyyt", i8 2, i32 trunc (i64 sub (i64 ptrtoint (ptr @"got.$ss5NeverOMn" to i64), i64 ptrtoint (ptr getelementptr inbounds (<{ i8, i32, [7 x i8], i8, i32, [4 x i8], i8 }>, ptr @"symbolic _____yScTyyt_____GSgG 2os21OSAllocatedUnfairLockV s5NeverO", i32 0, i32 4) to i64)) to i32), [4 x i8] c"GSgG", i8 0 }>, section "__TEXT,__swift5_typeref, regular", no_sanitize_address, align 2
@4 = private constant [5 x i8] c"task\00", section "__TEXT,__swift5_reflstr, regular", no_sanitize_address
@"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLCMF" = internal constant { i32, i32, i16, i16, i32, i32, i32, i32, i32, i32, i32 } { i32 trunc (i64 sub (i64 ptrtoint (ptr @"symbolic _____ 4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLC" to i64), i64 ptrtoint (ptr @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLCMF" to i64)) to i32), i32 0, i16 1, i16 12, i32 2, i32 0, i32 trunc (i64 sub (i64 ptrtoint (ptr @"symbolic _____ySayxGG 2os21OSAllocatedUnfairLockV" to i64), i64 ptrtoint (ptr getelementptr inbounds ({ i32, i32, i16, i16, i32, i32, i32, i32, i32, i32, i32 }, ptr @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLCMF", i32 0, i32 6) to i64)) to i32), i32 trunc (i64 sub (i64 ptrtoint (ptr @3 to i64), i64 ptrtoint (ptr getelementptr inbounds ({ i32, i32, i16, i16, i32, i32, i32, i32, i32, i32, i32 }, ptr @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLCMF", i32 0, i32 7) to i64)) to i32), i32 0, i32 trunc (i64 sub (i64 ptrtoint (ptr @"symbolic _____yScTyyt_____GSgG 2os21OSAllocatedUnfairLockV s5NeverO" to i64), i64 ptrtoint (ptr getelementptr inbounds ({ i32, i32, i16, i16, i32, i32, i32, i32, i32, i32, i32 }, ptr @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLCMF", i32 0, i32 9) to i64)) to i32), i32 trunc (i64 sub (i64 ptrtoint (ptr @4 to i64), i64 ptrtoint (ptr getelementptr inbounds ({ i32, i32, i16, i16, i32, i32, i32, i32, i32, i32, i32 }, ptr @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLCMF", i32 0, i32 10) to i64)) to i32) }, section "__TEXT,__swift5_fieldmd, regular", no_sanitize_address, align 4
@"_swift_FORCE_LOAD_$_swiftObjectiveC_$_null" = weak_odr hidden constant ptr @"_swift_FORCE_LOAD_$_swiftObjectiveC"
@"_swift_FORCE_LOAD_$_swift_Builtin_float_$_null" = weak_odr hidden constant ptr @"_swift_FORCE_LOAD_$_swift_Builtin_float"
@"_swift_FORCE_LOAD_$_swiftFoundation_$_null" = weak_odr hidden constant ptr @"_swift_FORCE_LOAD_$_swiftFoundation"
@"_swift_FORCE_LOAD_$_swiftCoreFoundation_$_null" = weak_odr hidden constant ptr @"_swift_FORCE_LOAD_$_swiftCoreFoundation"
@"_swift_FORCE_LOAD_$_swiftDispatch_$_null" = weak_odr hidden constant ptr @"_swift_FORCE_LOAD_$_swiftDispatch"
@"_swift_FORCE_LOAD_$_swiftXPC_$_null" = weak_odr hidden constant ptr @"_swift_FORCE_LOAD_$_swiftXPC"
@"_swift_FORCE_LOAD_$_swiftIOKit_$_null" = weak_odr hidden constant ptr @"_swift_FORCE_LOAD_$_swiftIOKit"
@"_swift_FORCE_LOAD_$_swiftos_$_null" = weak_odr hidden constant ptr @"_swift_FORCE_LOAD_$_swiftos"
@"$sScS12ContinuationV15BufferingPolicyOMn" = external global %swift.type_descriptor, align 4
@"got.$sScS12ContinuationV15BufferingPolicyOMn" = private unnamed_addr constant ptr @"$sScS12ContinuationV15BufferingPolicyOMn"
@"symbolic _____y_______G ScS12ContinuationV15BufferingPolicyO 4null6WindowV" = linkonce_odr hidden constant <{ i8, i32, [1 x i8], i8, i32, [3 x i8], i8 }> <{ i8 2, i32 trunc (i64 sub (i64 ptrtoint (ptr @"got.$sScS12ContinuationV15BufferingPolicyOMn" to i64), i64 ptrtoint (ptr getelementptr inbounds (<{ i8, i32, [1 x i8], i8, i32, [3 x i8], i8 }>, ptr @"symbolic _____y_______G ScS12ContinuationV15BufferingPolicyO 4null6WindowV", i32 0, i32 1) to i64)) to i32), [1 x i8] c"y", i8 1, i32 trunc (i64 sub (i64 ptrtoint (ptr @"$s4null6WindowVMn" to i64), i64 ptrtoint (ptr getelementptr inbounds (<{ i8, i32, [1 x i8], i8, i32, [3 x i8], i8 }>, ptr @"symbolic _____y_______G ScS12ContinuationV15BufferingPolicyO 4null6WindowV", i32 0, i32 4) to i64)) to i32), [3 x i8] c"__G", i8 0 }>, section "__TEXT,__swift5_typeref, regular", no_sanitize_address, align 2
@"$sScS12ContinuationV15BufferingPolicyOy4null6WindowV__GMd" = linkonce_odr hidden global { ptr } zeroinitializer, align 8
@"$sScS12ContinuationV15BufferingPolicyOy4null6WindowV__GMR" = linkonce_odr hidden constant { i32, i32 } { i32 trunc (i64 sub (i64 ptrtoint (ptr @"symbolic _____y_______G ScS12ContinuationV15BufferingPolicyO 4null6WindowV" to i64), i64 ptrtoint (ptr @"$sScS12ContinuationV15BufferingPolicyOy4null6WindowV__GMR" to i64)) to i32), i32 14 }, align 8
@"$sScS12ContinuationVMn" = external global %swift.type_descriptor, align 4
@"got.$sScS12ContinuationVMn" = private unnamed_addr constant ptr @"$sScS12ContinuationVMn"
@"symbolic _____y______G ScS12ContinuationV 4null6WindowV" = linkonce_odr hidden constant <{ i8, i32, [1 x i8], i8, i32, [2 x i8], i8 }> <{ i8 2, i32 trunc (i64 sub (i64 ptrtoint (ptr @"got.$sScS12ContinuationVMn" to i64), i64 ptrtoint (ptr getelementptr inbounds (<{ i8, i32, [1 x i8], i8, i32, [2 x i8], i8 }>, ptr @"symbolic _____y______G ScS12ContinuationV 4null6WindowV", i32 0, i32 1) to i64)) to i32), [1 x i8] c"y", i8 1, i32 trunc (i64 sub (i64 ptrtoint (ptr @"$s4null6WindowVMn" to i64), i64 ptrtoint (ptr getelementptr inbounds (<{ i8, i32, [1 x i8], i8, i32, [2 x i8], i8 }>, ptr @"symbolic _____y______G ScS12ContinuationV 4null6WindowV", i32 0, i32 4) to i64)) to i32), [2 x i8] c"_G", i8 0 }>, section "__TEXT,__swift5_typeref, regular", no_sanitize_address, align 2
@"$sScS12ContinuationVy4null6WindowV_GMd" = linkonce_odr hidden global { ptr } zeroinitializer, align 8
@"$sScS12ContinuationVy4null6WindowV_GMR" = linkonce_odr hidden constant { i32, i32 } { i32 trunc (i64 sub (i64 ptrtoint (ptr @"symbolic _____y______G ScS12ContinuationV 4null6WindowV" to i64), i64 ptrtoint (ptr @"$sScS12ContinuationVy4null6WindowV_GMR" to i64)) to i32), i32 13 }, align 8
@"symbolic ScSy_____G 4null6WindowV" = linkonce_odr hidden constant <{ [4 x i8], i8, i32, [1 x i8], i8 }> <{ [4 x i8] c"ScSy", i8 1, i32 trunc (i64 sub (i64 ptrtoint (ptr @"$s4null6WindowVMn" to i64), i64 ptrtoint (ptr getelementptr inbounds (<{ [4 x i8], i8, i32, [1 x i8], i8 }>, ptr @"symbolic ScSy_____G 4null6WindowV", i32 0, i32 2) to i64)) to i32), [1 x i8] c"G", i8 0 }>, section "__TEXT,__swift5_typeref, regular", no_sanitize_address, align 2
@"$sScSy4null6WindowVGMd" = linkonce_odr hidden global { ptr } zeroinitializer, align 8
@"$sScSy4null6WindowVGMR" = linkonce_odr hidden constant { i32, i32 } { i32 trunc (i64 sub (i64 ptrtoint (ptr @"symbolic ScSy_____G 4null6WindowV" to i64), i64 ptrtoint (ptr @"$sScSy4null6WindowVGMR" to i64)) to i32), i32 10 }, align 8
@"$sScS12ContinuationV15BufferingPolicyO9unboundedyADyx__GAFmlFWC" = external local_unnamed_addr constant i32, align 4
@"symbolic _____y_____G 4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLC AA6WindowV" = linkonce_odr hidden constant <{ i8, i32, [1 x i8], i8, i32, [1 x i8], i8 }> <{ i8 1, i32 trunc (i64 sub (i64 ptrtoint (ptr @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLCMn" to i64), i64 ptrtoint (ptr getelementptr inbounds (<{ i8, i32, [1 x i8], i8, i32, [1 x i8], i8 }>, ptr @"symbolic _____y_____G 4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLC AA6WindowV", i32 0, i32 1) to i64)) to i32), [1 x i8] c"y", i8 1, i32 trunc (i64 sub (i64 ptrtoint (ptr @"$s4null6WindowVMn" to i64), i64 ptrtoint (ptr getelementptr inbounds (<{ i8, i32, [1 x i8], i8, i32, [1 x i8], i8 }>, ptr @"symbolic _____y_____G 4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLC AA6WindowV", i32 0, i32 4) to i64)) to i32), [1 x i8] c"G", i8 0 }>, section "__TEXT,__swift5_typeref, regular", no_sanitize_address, align 2
@"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLCyAA6WindowVGMd" = linkonce_odr hidden global { ptr } zeroinitializer, align 8
@"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLCyAA6WindowVGMR" = linkonce_odr hidden constant { i32, i32 } { i32 trunc (i64 sub (i64 ptrtoint (ptr @"symbolic _____y_____G 4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLC AA6WindowV" to i64), i64 ptrtoint (ptr @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLCyAA6WindowVGMR" to i64)) to i32), i32 12 }, align 8
@"$s4null10ShapeTestsV5shapeyyYaKF7windowsL_2ofs10ArraySliceVyAA6WindowVGyyKXE_tYaKFTu" = internal global %swift.async_func_pointer <{ i32 trunc (i64 sub (i64 ptrtoint (ptr @"$s4null10ShapeTestsV5shapeyyYaKF7windowsL_2ofs10ArraySliceVyAA6WindowVGyyKXE_tYaKF" to i64), i64 ptrtoint (ptr @"$s4null10ShapeTestsV5shapeyyYaKF7windowsL_2ofs10ArraySliceVyAA6WindowVGyyKXE_tYaKFTu" to i64)) to i32), i32 16 }>, section "__TEXT,__const", no_sanitize_address, align 8
@".str.38.first.allSatisfy { $0.holdsStructure }" = private unnamed_addr constant [39 x i8] c"first.allSatisfy { $0.holdsStructure }\00"
@"$sytN" = external global %swift.full_existential_type
@"$ss5NeverON" = external global %swift.type, align 8
@"$ss5NeverOs5ErrorsWP" = external global ptr, align 8
@"$ss23_ContiguousArrayStorageCMn" = external global %swift.type_descriptor, align 4
@"got.$ss23_ContiguousArrayStorageCMn" = private unnamed_addr constant ptr @"$ss23_ContiguousArrayStorageCMn"
@"$s7Testing7CommentVMn" = external global %swift.type_descriptor, align 4
@"got.$s7Testing7CommentVMn" = private unnamed_addr constant ptr @"$s7Testing7CommentVMn"
@"symbolic _____y_____G s23_ContiguousArrayStorageC 7Testing7CommentV" = linkonce_odr hidden constant <{ i8, i32, [1 x i8], i8, i32, [1 x i8], i8 }> <{ i8 2, i32 trunc (i64 sub (i64 ptrtoint (ptr @"got.$ss23_ContiguousArrayStorageCMn" to i64), i64 ptrtoint (ptr getelementptr inbounds (<{ i8, i32, [1 x i8], i8, i32, [1 x i8], i8 }>, ptr @"symbolic _____y_____G s23_ContiguousArrayStorageC 7Testing7CommentV", i32 0, i32 1) to i64)) to i32), [1 x i8] c"y", i8 2, i32 trunc (i64 sub (i64 ptrtoint (ptr @"got.$s7Testing7CommentVMn" to i64), i64 ptrtoint (ptr getelementptr inbounds (<{ i8, i32, [1 x i8], i8, i32, [1 x i8], i8 }>, ptr @"symbolic _____y_____G s23_ContiguousArrayStorageC 7Testing7CommentV", i32 0, i32 4) to i64)) to i32), [1 x i8] c"G", i8 0 }>, section "__TEXT,__swift5_typeref, regular", no_sanitize_address, align 2
@"$ss23_ContiguousArrayStorageCy7Testing7CommentVGMd" = linkonce_odr hidden global { ptr } zeroinitializer, align 8
@"$ss23_ContiguousArrayStorageCy7Testing7CommentVGMR" = linkonce_odr hidden constant { i32, i32 } { i32 trunc (i64 sub (i64 ptrtoint (ptr @"symbolic _____y_____G s23_ContiguousArrayStorageC 7Testing7CommentV" to i64), i64 ptrtoint (ptr @"$ss23_ContiguousArrayStorageCy7Testing7CommentVGMR" to i64)) to i32), i32 12 }, align 8
@"$ss10ArraySliceVMn" = external global %swift.type_descriptor, align 4
@"got.$ss10ArraySliceVMn" = private unnamed_addr constant ptr @"$ss10ArraySliceVMn"
@"symbolic _____y_____GSg s10ArraySliceV 4null6WindowV" = linkonce_odr hidden constant <{ i8, i32, [1 x i8], i8, i32, [3 x i8], i8 }> <{ i8 2, i32 trunc (i64 sub (i64 ptrtoint (ptr @"got.$ss10ArraySliceVMn" to i64), i64 ptrtoint (ptr getelementptr inbounds (<{ i8, i32, [1 x i8], i8, i32, [3 x i8], i8 }>, ptr @"symbolic _____y_____GSg s10ArraySliceV 4null6WindowV", i32 0, i32 1) to i64)) to i32), [1 x i8] c"y", i8 1, i32 trunc (i64 sub (i64 ptrtoint (ptr @"$s4null6WindowVMn" to i64), i64 ptrtoint (ptr getelementptr inbounds (<{ i8, i32, [1 x i8], i8, i32, [3 x i8], i8 }>, ptr @"symbolic _____y_____GSg s10ArraySliceV 4null6WindowV", i32 0, i32 4) to i64)) to i32), [3 x i8] c"GSg", i8 0 }>, section "__TEXT,__swift5_typeref, regular", no_sanitize_address, align 2
@"$ss10ArraySliceVy4null6WindowVGSgMd" = linkonce_odr hidden global { ptr } zeroinitializer, align 8
@"$ss10ArraySliceVy4null6WindowVGSgMR" = linkonce_odr hidden constant { i32, i32 } { i32 trunc (i64 sub (i64 ptrtoint (ptr @"symbolic _____y_____GSg s10ArraySliceV 4null6WindowV" to i64), i64 ptrtoint (ptr @"$ss10ArraySliceVy4null6WindowVGSgMR" to i64)) to i32), i32 14 }, align 8
@"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLC17waitForEventCount_6withinSbSi_s8DurationVtYaFAA6WindowV_Tg5Tu" = internal global %swift.async_func_pointer <{ i32 trunc (i64 sub (i64 ptrtoint (ptr @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLC17waitForEventCount_6withinSbSi_s8DurationVtYaFAA6WindowV_Tg5" to i64), i64 ptrtoint (ptr @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLC17waitForEventCount_6withinSbSi_s8DurationVtYaFAA6WindowV_Tg5Tu" to i64)) to i32), i32 176 }>, section "__TEXT,__const", no_sanitize_address, align 8
@"symbolic _____yypG s23_ContiguousArrayStorageC" = linkonce_odr hidden constant <{ i8, i32, [4 x i8], i8 }> <{ i8 2, i32 trunc (i64 sub (i64 ptrtoint (ptr @"got.$ss23_ContiguousArrayStorageCMn" to i64), i64 ptrtoint (ptr getelementptr inbounds (<{ i8, i32, [4 x i8], i8 }>, ptr @"symbolic _____yypG s23_ContiguousArrayStorageC", i32 0, i32 1) to i64)) to i32), [4 x i8] c"yypG", i8 0 }>, section "__TEXT,__swift5_typeref, regular", no_sanitize_address, align 2
@"$ss23_ContiguousArrayStorageCyypGMd" = linkonce_odr hidden global { ptr } zeroinitializer, align 8
@"$ss23_ContiguousArrayStorageCyypGMR" = linkonce_odr hidden constant { i32, i32 } { i32 trunc (i64 sub (i64 ptrtoint (ptr @"symbolic _____yypG s23_ContiguousArrayStorageC" to i64), i64 ptrtoint (ptr @"$ss23_ContiguousArrayStorageCyypGMR" to i64)) to i32), i32 9 }, align 8
@"$sSSN" = external global %swift.type, align 8
@"$ss5ErrorMp" = external global %swift.protocol, align 4
@"got.$ss5ErrorMp" = private unnamed_addr constant ptr @"$ss5ErrorMp"
@"symbolic ______p s5ErrorP" = linkonce_odr hidden constant <{ i8, i32, [2 x i8], i8 }> <{ i8 2, i32 trunc (i64 sub (i64 ptrtoint (ptr @"got.$ss5ErrorMp" to i64), i64 ptrtoint (ptr getelementptr inbounds (<{ i8, i32, [2 x i8], i8 }>, ptr @"symbolic ______p s5ErrorP", i32 0, i32 1) to i64)) to i32), [2 x i8] c"_p", i8 0 }>, section "__TEXT,__swift5_typeref, regular", no_sanitize_address, align 2
@"$ss5Error_pMd" = linkonce_odr hidden global { ptr } zeroinitializer, align 8
@"$ss5Error_pMR" = linkonce_odr hidden constant { i32, i32 } { i32 trunc (i64 sub (i64 ptrtoint (ptr @"symbolic ______p s5ErrorP" to i64), i64 ptrtoint (ptr @"$ss5Error_pMR" to i64)) to i32), i32 7 }, align 8
@"$ss5ErrorWS" = external global ptr, align 8
@_swiftEmptyArrayStorage = external global %struct._SwiftEmptyArrayStorage, align 8
@"$ss15ContinuousClockVABs0B0sWL" = linkonce_odr hidden local_unnamed_addr global ptr null, align 8
@"$ss15ContinuousClockVs0B0sMc" = external global %swift.protocol_conformance_descriptor, align 4
@"$ss15ContinuousClockV7InstantVADs0C8ProtocolsWL" = linkonce_odr hidden local_unnamed_addr global ptr null, align 8
@"$ss15ContinuousClockV7InstantVs0C8ProtocolsMc" = external global %swift.protocol_conformance_descriptor, align 4
@"$ss5ClockP5sleep5until9tolerancey7InstantQz_8DurationQzSgtYaKFTjTu" = external local_unnamed_addr global %swift.async_func_pointer, align 8
@"$sScS12ContinuationV11YieldResultOMn" = external global %swift.type_descriptor, align 4
@"got.$sScS12ContinuationV11YieldResultOMn" = private unnamed_addr constant ptr @"$sScS12ContinuationV11YieldResultOMn"
@"symbolic _____y_______G ScS12ContinuationV11YieldResultO 4null6WindowV" = linkonce_odr hidden constant <{ i8, i32, [1 x i8], i8, i32, [3 x i8], i8 }> <{ i8 2, i32 trunc (i64 sub (i64 ptrtoint (ptr @"got.$sScS12ContinuationV11YieldResultOMn" to i64), i64 ptrtoint (ptr getelementptr inbounds (<{ i8, i32, [1 x i8], i8, i32, [3 x i8], i8 }>, ptr @"symbolic _____y_______G ScS12ContinuationV11YieldResultO 4null6WindowV", i32 0, i32 1) to i64)) to i32), [1 x i8] c"y", i8 1, i32 trunc (i64 sub (i64 ptrtoint (ptr @"$s4null6WindowVMn" to i64), i64 ptrtoint (ptr getelementptr inbounds (<{ i8, i32, [1 x i8], i8, i32, [3 x i8], i8 }>, ptr @"symbolic _____y_______G ScS12ContinuationV11YieldResultO 4null6WindowV", i32 0, i32 4) to i64)) to i32), [3 x i8] c"__G", i8 0 }>, section "__TEXT,__swift5_typeref, regular", no_sanitize_address, align 2
@"$sScS12ContinuationV11YieldResultOy4null6WindowV__GMd" = linkonce_odr hidden global { ptr } zeroinitializer, align 8
@"$sScS12ContinuationV11YieldResultOy4null6WindowV__GMR" = linkonce_odr hidden constant { i32, i32 } { i32 trunc (i64 sub (i64 ptrtoint (ptr @"symbolic _____y_______G ScS12ContinuationV11YieldResultO 4null6WindowV" to i64), i64 ptrtoint (ptr @"$sScS12ContinuationV11YieldResultOy4null6WindowV__GMR" to i64)) to i32), i32 14 }, align 8
@"symbolic ScPSg" = linkonce_odr hidden constant <{ [5 x i8], i8 }> <{ [5 x i8] c"ScPSg", i8 0 }>, section "__TEXT,__swift5_typeref, regular", no_sanitize_address, align 2
@"$sScPSgMd" = linkonce_odr hidden global { ptr } zeroinitializer, align 8
@"$sScPSgMR" = linkonce_odr hidden constant { i32, i32 } { i32 trunc (i64 sub (i64 ptrtoint (ptr @"symbolic ScPSg" to i64), i64 ptrtoint (ptr @"$sScPSgMR" to i64)) to i32), i32 5 }, align 8
@"$ss13ManagedBufferCMn" = external global %swift.type_descriptor, align 4
@"got.$ss13ManagedBufferCMn" = private unnamed_addr constant ptr @"$ss13ManagedBufferCMn"
@"symbolic _____ySay_____G_____G s13ManagedBufferCsRi__rlE 4null6WindowV So16os_unfair_lock_sV" = linkonce_odr hidden constant <{ i8, i32, [4 x i8], i8, i32, [1 x i8], i8, i32, [1 x i8], i8 }> <{ i8 2, i32 trunc (i64 sub (i64 ptrtoint (ptr @"got.$ss13ManagedBufferCMn" to i64), i64 ptrtoint (ptr getelementptr inbounds (<{ i8, i32, [4 x i8], i8, i32, [1 x i8], i8, i32, [1 x i8], i8 }>, ptr @"symbolic _____ySay_____G_____G s13ManagedBufferCsRi__rlE 4null6WindowV So16os_unfair_lock_sV", i32 0, i32 1) to i64)) to i32), [4 x i8] c"ySay", i8 1, i32 trunc (i64 sub (i64 ptrtoint (ptr @"$s4null6WindowVMn" to i64), i64 ptrtoint (ptr getelementptr inbounds (<{ i8, i32, [4 x i8], i8, i32, [1 x i8], i8, i32, [1 x i8], i8 }>, ptr @"symbolic _____ySay_____G_____G s13ManagedBufferCsRi__rlE 4null6WindowV So16os_unfair_lock_sV", i32 0, i32 4) to i64)) to i32), [1 x i8] c"G", i8 1, i32 trunc (i64 sub (i64 ptrtoint (ptr @"$sSo16os_unfair_lock_sVMn" to i64), i64 ptrtoint (ptr getelementptr inbounds (<{ i8, i32, [4 x i8], i8, i32, [1 x i8], i8, i32, [1 x i8], i8 }>, ptr @"symbolic _____ySay_____G_____G s13ManagedBufferCsRi__rlE 4null6WindowV So16os_unfair_lock_sV", i32 0, i32 7) to i64)) to i32), [1 x i8] c"G", i8 0 }>, section "__TEXT,__swift5_typeref, regular", no_sanitize_address, align 2
@"$ss13ManagedBufferCySay4null6WindowVGSo16os_unfair_lock_sVGMd" = linkonce_odr hidden global { ptr } zeroinitializer, align 8
@"$ss13ManagedBufferCySay4null6WindowVGSo16os_unfair_lock_sVGMR" = linkonce_odr hidden constant { i32, i32 } { i32 trunc (i64 sub (i64 ptrtoint (ptr @"symbolic _____ySay_____G_____G s13ManagedBufferCsRi__rlE 4null6WindowV So16os_unfair_lock_sV" to i64), i64 ptrtoint (ptr @"$ss13ManagedBufferCySay4null6WindowVGSo16os_unfair_lock_sVGMR" to i64)) to i32), i32 21 }, align 8
@"symbolic _____yScTyyt_____GSg_____G s13ManagedBufferCsRi__rlE s5NeverO So16os_unfair_lock_sV" = linkonce_odr hidden constant <{ i8, i32, [7 x i8], i8, i32, [3 x i8], i8, i32, [1 x i8], i8 }> <{ i8 2, i32 trunc (i64 sub (i64 ptrtoint (ptr @"got.$ss13ManagedBufferCMn" to i64), i64 ptrtoint (ptr getelementptr inbounds (<{ i8, i32, [7 x i8], i8, i32, [3 x i8], i8, i32, [1 x i8], i8 }>, ptr @"symbolic _____yScTyyt_____GSg_____G s13ManagedBufferCsRi__rlE s5NeverO So16os_unfair_lock_sV", i32 0, i32 1) to i64)) to i32), [7 x i8] c"yScTyyt", i8 2, i32 trunc (i64 sub (i64 ptrtoint (ptr @"got.$ss5NeverOMn" to i64), i64 ptrtoint (ptr getelementptr inbounds (<{ i8, i32, [7 x i8], i8, i32, [3 x i8], i8, i32, [1 x i8], i8 }>, ptr @"symbolic _____yScTyyt_____GSg_____G s13ManagedBufferCsRi__rlE s5NeverO So16os_unfair_lock_sV", i32 0, i32 4) to i64)) to i32), [3 x i8] c"GSg", i8 1, i32 trunc (i64 sub (i64 ptrtoint (ptr @"$sSo16os_unfair_lock_sVMn" to i64), i64 ptrtoint (ptr getelementptr inbounds (<{ i8, i32, [7 x i8], i8, i32, [3 x i8], i8, i32, [1 x i8], i8 }>, ptr @"symbolic _____yScTyyt_____GSg_____G s13ManagedBufferCsRi__rlE s5NeverO So16os_unfair_lock_sV", i32 0, i32 7) to i64)) to i32), [1 x i8] c"G", i8 0 }>, section "__TEXT,__swift5_typeref, regular", no_sanitize_address, align 2
@"$ss13ManagedBufferCyScTyyts5NeverOGSgSo16os_unfair_lock_sVGMd" = linkonce_odr hidden global { ptr } zeroinitializer, align 8
@"$ss13ManagedBufferCyScTyyts5NeverOGSgSo16os_unfair_lock_sVGMR" = linkonce_odr hidden constant { i32, i32 } { i32 trunc (i64 sub (i64 ptrtoint (ptr @"symbolic _____yScTyyt_____GSg_____G s13ManagedBufferCsRi__rlE s5NeverO So16os_unfair_lock_sV" to i64), i64 ptrtoint (ptr @"$ss13ManagedBufferCyScTyyts5NeverOGSgSo16os_unfair_lock_sVGMR" to i64)) to i32), i32 26 }, align 8
@"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLC6streamADyxGScSyxG_tcfcyyYacfU_AA6WindowV_Tg5Tu" = internal global %swift.async_func_pointer <{ i32 trunc (i64 sub (i64 ptrtoint (ptr @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLC6streamADyxGScSyxG_tcfcyyYacfU_AA6WindowV_Tg5" to i64), i64 ptrtoint (ptr @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLC6streamADyxGScSyxG_tcfcyyYacfU_AA6WindowV_Tg5Tu" to i64)) to i32), i32 96 }>, section "__TEXT,__const", no_sanitize_address, align 8
@"symbolic ScA_pSg" = linkonce_odr hidden constant <{ [7 x i8], i8 }> <{ [7 x i8] c"ScA_pSg", i8 0 }>, section "__TEXT,__swift5_typeref, regular", no_sanitize_address, align 2
@"symbolic _____ySay_____GG 2os21OSAllocatedUnfairLockV 4null6WindowV" = linkonce_odr hidden constant <{ i8, i32, [4 x i8], i8, i32, [2 x i8], i8 }> <{ i8 2, i32 trunc (i64 sub (i64 ptrtoint (ptr @"got.$s2os21OSAllocatedUnfairLockVMn" to i64), i64 ptrtoint (ptr getelementptr inbounds (<{ i8, i32, [4 x i8], i8, i32, [2 x i8], i8 }>, ptr @"symbolic _____ySay_____GG 2os21OSAllocatedUnfairLockV 4null6WindowV", i32 0, i32 1) to i64)) to i32), [4 x i8] c"ySay", i8 1, i32 trunc (i64 sub (i64 ptrtoint (ptr @"$s4null6WindowVMn" to i64), i64 ptrtoint (ptr getelementptr inbounds (<{ i8, i32, [4 x i8], i8, i32, [2 x i8], i8 }>, ptr @"symbolic _____ySay_____GG 2os21OSAllocatedUnfairLockV 4null6WindowV", i32 0, i32 4) to i64)) to i32), [2 x i8] c"GG", i8 0 }>, section "__TEXT,__swift5_typeref, regular", no_sanitize_address, align 2
@"\01l__swift5_reflection_descriptor" = private constant { i32, i32, i32, i32, i32, i32 } { i32 3, i32 0, i32 0, i32 trunc (i64 sub (i64 ptrtoint (ptr @"symbolic ScA_pSg" to i64), i64 ptrtoint (ptr getelementptr inbounds ({ i32, i32, i32, i32, i32, i32 }, ptr @"\01l__swift5_reflection_descriptor", i32 0, i32 3) to i64)) to i32), i32 trunc (i64 sub (i64 ptrtoint (ptr @"symbolic ScSy_____G 4null6WindowV" to i64), i64 ptrtoint (ptr getelementptr inbounds ({ i32, i32, i32, i32, i32, i32 }, ptr @"\01l__swift5_reflection_descriptor", i32 0, i32 4) to i64)) to i32), i32 trunc (i64 sub (i64 ptrtoint (ptr @"symbolic _____ySay_____GG 2os21OSAllocatedUnfairLockV 4null6WindowV" to i64), i64 ptrtoint (ptr getelementptr inbounds ({ i32, i32, i32, i32, i32, i32 }, ptr @"\01l__swift5_reflection_descriptor", i32 0, i32 5) to i64)) to i32) }, section "__TEXT,__swift5_capture, regular", no_sanitize_address, align 4
@metadata = private constant %swift.full_boxmetadata { ptr @__swift_closure_destructor, ptr null, %swift.type { i64 1024 }, i32 16, ptr @"\01l__swift5_reflection_descriptor" }, align 8
@"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLC6streamADyxGScSyxG_tcfcyyYacfU_AA6WindowV_Tg5TATu" = internal global %swift.async_func_pointer <{ i32 trunc (i64 sub (i64 ptrtoint (ptr @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLC6streamADyxGScSyxG_tcfcyyYacfU_AA6WindowV_Tg5TA" to i64), i64 ptrtoint (ptr @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLC6streamADyxGScSyxG_tcfcyyYacfU_AA6WindowV_Tg5TATu" to i64)) to i32), i32 32 }>, section "__TEXT,__const", no_sanitize_address, align 8
@"$sxIeAgHr_xs5Error_pIegHrzo_s8SendableRzs5NeverORs_r0_lTRyt_Tg5Tu" = linkonce_odr hidden global %swift.async_func_pointer <{ i32 trunc (i64 sub (i64 ptrtoint (ptr @"$sxIeAgHr_xs5Error_pIegHrzo_s8SendableRzs5NeverORs_r0_lTRyt_Tg5" to i64), i64 ptrtoint (ptr @"$sxIeAgHr_xs5Error_pIegHrzo_s8SendableRzs5NeverORs_r0_lTRyt_Tg5Tu" to i64)) to i32), i32 32 }>, section "__TEXT,__const", no_sanitize_address, align 8
@"symbolic ytIeAgHr_" = linkonce_odr hidden constant <{ [9 x i8], i8 }> <{ [9 x i8] c"ytIeAgHr_", i8 0 }>, section "__TEXT,__swift5_typeref, regular", no_sanitize_address, align 2
@"\01l__swift5_reflection_descriptor.9" = private constant { i32, i32, i32, i32 } { i32 1, i32 0, i32 0, i32 trunc (i64 sub (i64 ptrtoint (ptr @"symbolic ytIeAgHr_" to i64), i64 ptrtoint (ptr getelementptr inbounds ({ i32, i32, i32, i32 }, ptr @"\01l__swift5_reflection_descriptor.9", i32 0, i32 3) to i64)) to i32) }, section "__TEXT,__swift5_capture, regular", no_sanitize_address, align 4
@metadata.11 = private constant %swift.full_boxmetadata { ptr @__swift_closure_destructor.10, ptr null, %swift.type { i64 1024 }, i32 16, ptr @"\01l__swift5_reflection_descriptor.9" }, align 8
@"$sxIeAgHr_xs5Error_pIegHrzo_s8SendableRzs5NeverORs_r0_lTRyt_Tg5TATu" = internal global %swift.async_func_pointer <{ i32 trunc (i64 sub (i64 ptrtoint (ptr @"$sxIeAgHr_xs5Error_pIegHrzo_s8SendableRzs5NeverORs_r0_lTRyt_Tg5TA" to i64), i64 ptrtoint (ptr @"$sxIeAgHr_xs5Error_pIegHrzo_s8SendableRzs5NeverORs_r0_lTRyt_Tg5TATu" to i64)) to i32), i32 32 }>, section "__TEXT,__const", no_sanitize_address, align 8
@"$sScS8IteratorVMn" = external global %swift.type_descriptor, align 4
@"got.$sScS8IteratorVMn" = private unnamed_addr constant ptr @"$sScS8IteratorVMn"
@"symbolic _____y______G ScS8IteratorV 4null6WindowV" = linkonce_odr hidden constant <{ i8, i32, [1 x i8], i8, i32, [2 x i8], i8 }> <{ i8 2, i32 trunc (i64 sub (i64 ptrtoint (ptr @"got.$sScS8IteratorVMn" to i64), i64 ptrtoint (ptr getelementptr inbounds (<{ i8, i32, [1 x i8], i8, i32, [2 x i8], i8 }>, ptr @"symbolic _____y______G ScS8IteratorV 4null6WindowV", i32 0, i32 1) to i64)) to i32), [1 x i8] c"y", i8 1, i32 trunc (i64 sub (i64 ptrtoint (ptr @"$s4null6WindowVMn" to i64), i64 ptrtoint (ptr getelementptr inbounds (<{ i8, i32, [1 x i8], i8, i32, [2 x i8], i8 }>, ptr @"symbolic _____y______G ScS8IteratorV 4null6WindowV", i32 0, i32 4) to i64)) to i32), [2 x i8] c"_G", i8 0 }>, section "__TEXT,__swift5_typeref, regular", no_sanitize_address, align 2
@"$sScS8IteratorVy4null6WindowV_GMd" = linkonce_odr hidden global { ptr } zeroinitializer, align 8
@"$sScS8IteratorVy4null6WindowV_GMR" = linkonce_odr hidden constant { i32, i32 } { i32 trunc (i64 sub (i64 ptrtoint (ptr @"symbolic _____y______G ScS8IteratorV 4null6WindowV" to i64), i64 ptrtoint (ptr @"$sScS8IteratorVy4null6WindowV_GMR" to i64)) to i32), i32 13 }, align 8
@"$sScS8IteratorV4next9isolationxSgScA_pSgYi_tYaFTu" = external local_unnamed_addr global %swift.async_func_pointer, align 8
@"symbolic _____y_____G s23_ContiguousArrayStorageC 4null6WindowV" = linkonce_odr hidden constant <{ i8, i32, [1 x i8], i8, i32, [1 x i8], i8 }> <{ i8 2, i32 trunc (i64 sub (i64 ptrtoint (ptr @"got.$ss23_ContiguousArrayStorageCMn" to i64), i64 ptrtoint (ptr getelementptr inbounds (<{ i8, i32, [1 x i8], i8, i32, [1 x i8], i8 }>, ptr @"symbolic _____y_____G s23_ContiguousArrayStorageC 4null6WindowV", i32 0, i32 1) to i64)) to i32), [1 x i8] c"y", i8 1, i32 trunc (i64 sub (i64 ptrtoint (ptr @"$s4null6WindowVMn" to i64), i64 ptrtoint (ptr getelementptr inbounds (<{ i8, i32, [1 x i8], i8, i32, [1 x i8], i8 }>, ptr @"symbolic _____y_____G s23_ContiguousArrayStorageC 4null6WindowV", i32 0, i32 4) to i64)) to i32), [1 x i8] c"G", i8 0 }>, section "__TEXT,__swift5_typeref, regular", no_sanitize_address, align 2
@"$ss23_ContiguousArrayStorageCy4null6WindowVGMd" = linkonce_odr hidden global { ptr } zeroinitializer, align 8
@"$ss23_ContiguousArrayStorageCy4null6WindowVGMR" = linkonce_odr hidden constant { i32, i32 } { i32 trunc (i64 sub (i64 ptrtoint (ptr @"symbolic _____y_____G s23_ContiguousArrayStorageC 4null6WindowV" to i64), i64 ptrtoint (ptr @"$ss23_ContiguousArrayStorageCy4null6WindowVGMR" to i64)) to i32), i32 12 }, align 8
@"$s4null10ShapeTestsV09$s4null10bC55V5shape4TestfMp_33testContentRecord51037c1b14198448fMu_33_33B5CAB58C018CD4C6535CC4D1011521LLs6UInt32V4kind_AG9reserved1SbSv_S2VSgSutXC8accessorSu7contextSu9reserved2tvpZfiSbSv_SVAJSutcfU_7Testing4TestVyYaYbcfu_Tu" = internal global %swift.async_func_pointer <{ i32 trunc (i64 sub (i64 ptrtoint (ptr @"$s4null10ShapeTestsV09$s4null10bC55V5shape4TestfMp_33testContentRecord51037c1b14198448fMu_33_33B5CAB58C018CD4C6535CC4D1011521LLs6UInt32V4kind_AG9reserved1SbSv_S2VSgSutXC8accessorSu7contextSu9reserved2tvpZfiSbSv_SVAJSutcfU_7Testing4TestVyYaYbcfu_" to i64), i64 ptrtoint (ptr @"$s4null10ShapeTestsV09$s4null10bC55V5shape4TestfMp_33testContentRecord51037c1b14198448fMu_33_33B5CAB58C018CD4C6535CC4D1011521LLs6UInt32V4kind_AG9reserved1SbSv_S2VSgSutXC8accessorSu7contextSu9reserved2tvpZfiSbSv_SVAJSutcfU_7Testing4TestVyYaYbcfu_Tu" to i64)) to i32), i32 16 }>, section "__TEXT,__const", no_sanitize_address, align 8
@"$s4null10ShapeTestsV09$s4null10bC47V5shape4TestfMp_25generator51037c1b14198448fMu_33_33B5CAB58C018CD4C6535CC4D1011521LL7Testing4TestVyYaYbFZTu" = internal global %swift.async_func_pointer <{ i32 trunc (i64 sub (i64 ptrtoint (ptr @"$s4null10ShapeTestsV09$s4null10bC47V5shape4TestfMp_25generator51037c1b14198448fMu_33_33B5CAB58C018CD4C6535CC4D1011521LL7Testing4TestVyYaYbFZ" to i64), i64 ptrtoint (ptr @"$s4null10ShapeTestsV09$s4null10bC47V5shape4TestfMp_25generator51037c1b14198448fMu_33_33B5CAB58C018CD4C6535CC4D1011521LL7Testing4TestVyYaYbFZTu" to i64)) to i32), i32 16 }>, section "__TEXT,__const", no_sanitize_address, align 8
@".str.61.a throwing closure parameter in a local async throws function" = private unnamed_addr constant [62 x i8] c"a throwing closure parameter in a local async throws function\00"
@"$s4null10ShapeTestsV09$s4null10bC47V5shape4TestfMp_25generator51037c1b14198448fMu_33_33B5CAB58C018CD4C6535CC4D1011521LL7Testing4TestVyYaYbFZyyYaYbKcfu_Tf4d_nTu" = internal global %swift.async_func_pointer <{ i32 trunc (i64 sub (i64 ptrtoint (ptr @"$s4null10ShapeTestsV09$s4null10bC47V5shape4TestfMp_25generator51037c1b14198448fMu_33_33B5CAB58C018CD4C6535CC4D1011521LL7Testing4TestVyYaYbFZyyYaYbKcfu_Tf4d_n" to i64), i64 ptrtoint (ptr @"$s4null10ShapeTestsV09$s4null10bC47V5shape4TestfMp_25generator51037c1b14198448fMu_33_33B5CAB58C018CD4C6535CC4D1011521LL7Testing4TestVyYaYbFZyyYaYbKcfu_Tf4d_nTu" to i64)) to i32), i32 16 }>, section "__TEXT,__const", no_sanitize_address, align 8
@"$s4null43$s4null10ShapeTests5SuitefMp_9generatorfMu_33_33B5CAB58C018CD4C6535CC4D1011521LL7Testing4TestVyYaYbFTu" = internal global %swift.async_func_pointer <{ i32 trunc (i64 sub (i64 ptrtoint (ptr @"$s4null43$s4null10ShapeTests5SuitefMp_9generatorfMu_33_33B5CAB58C018CD4C6535CC4D1011521LL7Testing4TestVyYaYbF" to i64), i64 ptrtoint (ptr @"$s4null43$s4null10ShapeTests5SuitefMp_9generatorfMu_33_33B5CAB58C018CD4C6535CC4D1011521LL7Testing4TestVyYaYbFTu" to i64)) to i32), i32 16 }>, section "__TEXT,__const", no_sanitize_address, align 8
@"$s7Testing10SuiteTraitMp" = external global %swift.protocol, align 4
@"got.$s7Testing10SuiteTraitMp" = private unnamed_addr constant ptr @"$s7Testing10SuiteTraitMp"
@"symbolic _____y______pG s23_ContiguousArrayStorageC 7Testing10SuiteTraitP" = linkonce_odr hidden constant <{ i8, i32, [1 x i8], i8, i32, [3 x i8], i8 }> <{ i8 2, i32 trunc (i64 sub (i64 ptrtoint (ptr @"got.$ss23_ContiguousArrayStorageCMn" to i64), i64 ptrtoint (ptr getelementptr inbounds (<{ i8, i32, [1 x i8], i8, i32, [3 x i8], i8 }>, ptr @"symbolic _____y______pG s23_ContiguousArrayStorageC 7Testing10SuiteTraitP", i32 0, i32 1) to i64)) to i32), [1 x i8] c"y", i8 2, i32 trunc (i64 sub (i64 ptrtoint (ptr @"got.$s7Testing10SuiteTraitMp" to i64), i64 ptrtoint (ptr getelementptr inbounds (<{ i8, i32, [1 x i8], i8, i32, [3 x i8], i8 }>, ptr @"symbolic _____y______pG s23_ContiguousArrayStorageC 7Testing10SuiteTraitP", i32 0, i32 4) to i64)) to i32), [3 x i8] c"_pG", i8 0 }>, section "__TEXT,__swift5_typeref, regular", no_sanitize_address, align 2
@"$ss23_ContiguousArrayStorageCy7Testing10SuiteTrait_pGMd" = linkonce_odr hidden global { ptr } zeroinitializer, align 8
@"$ss23_ContiguousArrayStorageCy7Testing10SuiteTrait_pGMR" = linkonce_odr hidden constant { i32, i32 } { i32 trunc (i64 sub (i64 ptrtoint (ptr @"symbolic _____y______pG s23_ContiguousArrayStorageC 7Testing10SuiteTraitP" to i64), i64 ptrtoint (ptr @"$ss23_ContiguousArrayStorageCy7Testing10SuiteTrait_pGMR" to i64)) to i32), i32 14 }, align 8
@"$sS2iSzsWL" = linkonce_odr hidden local_unnamed_addr global ptr null, align 8
@"$sSiSzsMc" = external global %swift.protocol_conformance_descriptor, align 4
@"$s7Testing14TimeLimitTraitVAA05SuiteD0AAWP" = external global ptr, align 8
@"$sSo16os_unfair_lock_sVWV" = linkonce_odr hidden constant %swift.vwtable { ptr @__swift_memcpy4_4, ptr @__swift_noop_void_return, ptr @__swift_memcpy4_4, ptr @__swift_memcpy4_4, ptr @__swift_memcpy4_4, ptr @__swift_memcpy4_4, ptr @"$sSo16os_unfair_lock_sVwet", ptr @"$sSo16os_unfair_lock_sVwst", i64 4, i64 4, i32 33554435, i32 0 }, align 8
@.str.3.__C = private constant [4 x i8] c"__C\00"
@"$sSoMXM" = linkonce_odr hidden constant <{ i32, i32, i32 }> <{ i32 0, i32 0, i32 trunc (i64 sub (i64 ptrtoint (ptr @.str.3.__C to i64), i64 ptrtoint (ptr getelementptr inbounds (<{ i32, i32, i32 }>, ptr @"$sSoMXM", i32 0, i32 2) to i64)) to i32) }>, section "__TEXT,__constg_swiftt", align 4
@.str.16.os_unfair_lock_s = private constant [17 x i8] c"os_unfair_lock_s\00"
@"$sSo16os_unfair_lock_sVMn" = linkonce_odr hidden constant <{ i32, i32, i32, i32, i32, i32, i32, i32 }> <{ i32 131089, i32 trunc (i64 sub (i64 ptrtoint (ptr @"$sSoMXM" to i64), i64 ptrtoint (ptr getelementptr inbounds (<{ i32, i32, i32, i32, i32, i32, i32, i32 }>, ptr @"$sSo16os_unfair_lock_sVMn", i32 0, i32 1) to i64)) to i32), i32 trunc (i64 sub (i64 ptrtoint (ptr @.str.16.os_unfair_lock_s to i64), i64 ptrtoint (ptr getelementptr inbounds (<{ i32, i32, i32, i32, i32, i32, i32, i32 }>, ptr @"$sSo16os_unfair_lock_sVMn", i32 0, i32 2) to i64)) to i32), i32 trunc (i64 sub (i64 ptrtoint (ptr @"$sSo16os_unfair_lock_sVMa" to i64), i64 ptrtoint (ptr getelementptr inbounds (<{ i32, i32, i32, i32, i32, i32, i32, i32 }>, ptr @"$sSo16os_unfair_lock_sVMn", i32 0, i32 3) to i64)) to i32), i32 trunc (i64 sub (i64 ptrtoint (ptr @"$sSo16os_unfair_lock_sVMF" to i64), i64 ptrtoint (ptr getelementptr inbounds (<{ i32, i32, i32, i32, i32, i32, i32, i32 }>, ptr @"$sSo16os_unfair_lock_sVMn", i32 0, i32 4) to i64)) to i32), i32 1, i32 2, i32 0 }>, section "__TEXT,__constg_swiftt", align 4
@"$sSo16os_unfair_lock_sVMf" = linkonce_odr hidden constant <{ ptr, ptr, i64, ptr, i32, [4 x i8] }> <{ ptr null, ptr @"$sSo16os_unfair_lock_sVWV", i64 512, ptr @"$sSo16os_unfair_lock_sVMn", i32 0, [4 x i8] zeroinitializer }>, align 8
@"$sSo16os_unfair_lock_sVML" = linkonce_odr hidden local_unnamed_addr global ptr null, align 8
@"symbolic _____ So16os_unfair_lock_sV" = linkonce_odr hidden constant <{ i8, i32, i8 }> <{ i8 1, i32 trunc (i64 sub (i64 ptrtoint (ptr @"$sSo16os_unfair_lock_sVMn" to i64), i64 ptrtoint (ptr getelementptr inbounds (<{ i8, i32, i8 }>, ptr @"symbolic _____ So16os_unfair_lock_sV", i32 0, i32 1) to i64)) to i32), i8 0 }>, section "__TEXT,__swift5_typeref, regular", no_sanitize_address, align 2
@"$sSo16os_unfair_lock_sVMB" = linkonce_odr hidden constant { i32, i32, i32, i32, i32 } { i32 trunc (i64 sub (i64 ptrtoint (ptr @"symbolic _____ So16os_unfair_lock_sV" to i64), i64 ptrtoint (ptr @"$sSo16os_unfair_lock_sVMB" to i64)) to i32), i32 4, i32 65540, i32 4, i32 0 }, section "__TEXT,__swift5_builtin, regular", no_sanitize_address, align 4
@"$ss6UInt32VMn" = external global %swift.type_descriptor, align 4
@"got.$ss6UInt32VMn" = private unnamed_addr constant ptr @"$ss6UInt32VMn"
@"symbolic _____ s6UInt32V" = linkonce_odr hidden constant <{ i8, i32, i8 }> <{ i8 2, i32 trunc (i64 sub (i64 ptrtoint (ptr @"got.$ss6UInt32VMn" to i64), i64 ptrtoint (ptr getelementptr inbounds (<{ i8, i32, i8 }>, ptr @"symbolic _____ s6UInt32V", i32 0, i32 1) to i64)) to i32), i8 0 }>, section "__TEXT,__swift5_typeref, regular", no_sanitize_address, align 2
@5 = private constant [23 x i8] c"_os_unfair_lock_opaque\00", section "__TEXT,__swift5_reflstr, regular", no_sanitize_address
@"$sSo16os_unfair_lock_sVMF" = linkonce_odr hidden constant { i32, i32, i16, i16, i32, i32, i32, i32 } { i32 trunc (i64 sub (i64 ptrtoint (ptr @"symbolic _____ So16os_unfair_lock_sV" to i64), i64 ptrtoint (ptr @"$sSo16os_unfair_lock_sVMF" to i64)) to i32), i32 0, i16 0, i16 12, i32 1, i32 2, i32 trunc (i64 sub (i64 ptrtoint (ptr @"symbolic _____ s6UInt32V" to i64), i64 ptrtoint (ptr getelementptr inbounds ({ i32, i32, i16, i16, i32, i32, i32, i32 }, ptr @"$sSo16os_unfair_lock_sVMF", i32 0, i32 6) to i64)) to i32), i32 trunc (i64 sub (i64 ptrtoint (ptr @5 to i64), i64 ptrtoint (ptr getelementptr inbounds ({ i32, i32, i16, i16, i32, i32, i32, i32 }, ptr @"$sSo16os_unfair_lock_sVMF", i32 0, i32 7) to i64)) to i32) }, section "__TEXT,__swift5_fieldmd, regular", no_sanitize_address, align 4
@"$s4null6WindowVs23CustomStringConvertibleAAHc" = private constant i32 trunc (i64 sub (i64 ptrtoint (ptr @"$s4null6WindowVs23CustomStringConvertibleAAMc" to i64), i64 ptrtoint (ptr @"$s4null6WindowVs23CustomStringConvertibleAAHc" to i64)) to i32), section "__TEXT, __swift5_proto, regular", no_sanitize_address, align 4
@"$s4null8RegistryCScAAAHc" = private constant i32 trunc (i64 sub (i64 ptrtoint (ptr @"$s4null8RegistryCScAAAMc" to i64), i64 ptrtoint (ptr @"$s4null8RegistryCScAAAHc" to i64)) to i32), section "__TEXT, __swift5_proto, regular", no_sanitize_address, align 4
@"$s4null6WindowVHn" = private constant %swift.type_metadata_record { i32 trunc (i64 sub (i64 ptrtoint (ptr @"$s4null6WindowVMn" to i64), i64 ptrtoint (ptr @"$s4null6WindowVHn" to i64)) to i32) }, section "__TEXT, __swift5_types, regular", no_sanitize_address, align 4
@"$s4null8RegistryCHn" = private constant %swift.type_metadata_record { i32 trunc (i64 sub (i64 ptrtoint (ptr @"$s4null8RegistryCMn" to i64), i64 ptrtoint (ptr @"$s4null8RegistryCHn" to i64)) to i32) }, section "__TEXT, __swift5_types, regular", no_sanitize_address, align 4
@"$s4null10ShapeTestsVHn" = private constant %swift.type_metadata_record { i32 trunc (i64 sub (i64 ptrtoint (ptr @"$s4null10ShapeTestsVMn" to i64), i64 ptrtoint (ptr @"$s4null10ShapeTestsVHn" to i64)) to i32) }, section "__TEXT, __swift5_types, regular", no_sanitize_address, align 4
@"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLCHn" = private constant %swift.type_metadata_record { i32 trunc (i64 sub (i64 ptrtoint (ptr @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLCMn" to i64), i64 ptrtoint (ptr @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLCHn" to i64)) to i32) }, section "__TEXT, __swift5_types, regular", no_sanitize_address, align 4
@"$sSo16os_unfair_lock_sVHn" = private constant %swift.type_metadata_record { i32 trunc (i64 sub (i64 ptrtoint (ptr @"$sSo16os_unfair_lock_sVMn" to i64), i64 ptrtoint (ptr @"$sSo16os_unfair_lock_sVHn" to i64)) to i32) }, section "__TEXT, __swift5_types, regular", no_sanitize_address, align 4
@__swift_reflection_version = linkonce_odr hidden constant i16 3
@llvm.swift_module_hash = private constant [16 x i8] c"xb-\14\9F\BF\07i\F5y\97.\CA:0U", section "__LLVM,__swift_modhash"
@generic_ro_datas = internal global [2 x ptr] [ptr getelementptr inbounds (i8, ptr @2, i32 40), ptr getelementptr inbounds (i8, ptr @2, i32 112)], section "__DATA,__objc_clsrolist,regular", no_sanitize_address, align 8
@"objc_classes_$s4null8RegistryCN" = internal global ptr @"$s4null8RegistryCN", section "__DATA,__objc_classlist,regular,no_dead_strip", no_sanitize_address, align 8
@llvm.used = appending global [31 x ptr] [ptr @"\01l__swift5_reflection_descriptor", ptr @"\01l__swift5_reflection_descriptor.9", ptr @"$s4null10ShapeTestsV09$s4null10bC55V5shape4TestfMp_33testContentRecord51037c1b14198448fMu_33_33B5CAB58C018CD4C6535CC4D1011521LLs6UInt32V4kind_AG9reserved1SbSv_S2VSgSutXC8accessorSu7contextSu9reserved2tvau", ptr @"$s4null10ShapeTestsV09$s4null10bC55V5shape4TestfMp_33testContentRecord51037c1b14198448fMu_33_33B5CAB58C018CD4C6535CC4D1011521LLs6UInt32V4kind_AG9reserved1SbSv_S2VSgSutXC8accessorSu7contextSu9reserved2tvpZ", ptr @"$s4null10ShapeTestsVHn", ptr @"$s4null10ShapeTestsVMF", ptr @"$s4null52$s4null10ShapeTests5SuitefMp_17testContentRecordfMu_33_33B5CAB58C018CD4C6535CC4D1011521LLs6UInt32V4kind_AE9reserved1SbSv_S2VSgSutXC8accessorSu7contextSu9reserved2tvau", ptr @"$s4null52$s4null10ShapeTests5SuitefMp_17testContentRecordfMu_33_33B5CAB58C018CD4C6535CC4D1011521LLs6UInt32V4kind_AE9reserved1SbSv_S2VSgSutXC8accessorSu7contextSu9reserved2tvp", ptr @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLCHn", ptr @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLCMF", ptr @"$s4null6WindowVHn", ptr @"$s4null6WindowVMF", ptr @"$s4null6WindowVs23CustomStringConvertibleAAHc", ptr @"$s4null8RegistryCHn", ptr @"$s4null8RegistryCMF", ptr @"$s4null8RegistryCScAAAHc", ptr @"$sSo16os_unfair_lock_sVHn", ptr @"$sSo16os_unfair_lock_sVMB", ptr @"$sSo16os_unfair_lock_sVMF", ptr @__swift_reflection_version, ptr @"_swift_FORCE_LOAD_$_swiftCoreFoundation_$_null", ptr @"_swift_FORCE_LOAD_$_swiftDispatch_$_null", ptr @"_swift_FORCE_LOAD_$_swiftFoundation_$_null", ptr @"_swift_FORCE_LOAD_$_swiftIOKit_$_null", ptr @"_swift_FORCE_LOAD_$_swiftObjectiveC_$_null", ptr @"_swift_FORCE_LOAD_$_swiftXPC_$_null", ptr @"_swift_FORCE_LOAD_$_swift_Builtin_float_$_null", ptr @"_swift_FORCE_LOAD_$_swiftos_$_null", ptr @generic_ro_datas, ptr @llvm.swift_module_hash, ptr @"objc_classes_$s4null8RegistryCN"], section "llvm.metadata"

@"$s4null6WindowVN" = hidden alias %swift.type, getelementptr inbounds (<{ ptr, ptr, i64, ptr, i32, [4 x i8] }>, ptr @"$s4null6WindowVMf", i32 0, i32 2)
@"$s4null8RegistryCACycfCTq" = hidden alias %swift.method_descriptor, getelementptr inbounds (<{ i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, %swift.method_descriptor, %swift.method_descriptor, %swift.method_descriptor }>, ptr @"$s4null8RegistryCMn", i32 0, i32 13)
@"$s4null8RegistryC15subscriberCount7forPathSiSS_tFTq" = hidden alias %swift.method_descriptor, getelementptr inbounds (<{ i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, %swift.method_descriptor, %swift.method_descriptor, %swift.method_descriptor }>, ptr @"$s4null8RegistryCMn", i32 0, i32 14)
@"$s4null8RegistryC7stopAllyyFTq" = hidden alias %swift.method_descriptor, getelementptr inbounds (<{ i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, %swift.method_descriptor, %swift.method_descriptor, %swift.method_descriptor }>, ptr @"$s4null8RegistryCMn", i32 0, i32 15)
@"$s4null8RegistryCN" = hidden alias %swift.type, getelementptr inbounds (<{ ptr, ptr, ptr, i64, ptr, ptr, ptr, ptr, i32, i32, i32, i16, i16, i32, i32, ptr, ptr, i64, ptr, ptr, ptr }>, ptr @"$s4null8RegistryCMf", i32 0, i32 3)
@"$s4null10ShapeTestsVN" = hidden alias %swift.type, getelementptr inbounds (<{ ptr, ptr, i64, ptr }>, ptr @"$s4null10ShapeTestsVMf", i32 0, i32 2)

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(none)
define hidden swiftcc i64 @"$s4null6WindowV1nSivg"(i64 returned %0) local_unnamed_addr #0 {
  ret i64 %0
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(none)
define hidden swiftcc i64 @"$s4null6WindowV1nACSi_tcfC"(i64 returned %0) local_unnamed_addr #0 {
  ret i64 %0
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(none)
define hidden swiftcc i1 @"$s4null6WindowV14holdsStructureSbvg"(i64 %0) local_unnamed_addr #0 {
  %2 = and i64 %0, -9223372036854775807
  %3 = icmp eq i64 %2, 1
  ret i1 %3
}

define hidden swiftcc { i64, ptr } @"$s4null6WindowV11descriptionSSvg"(i64 %0) local_unnamed_addr #1 {
  %2 = alloca %TSS, align 8
  %3 = alloca %TSi, align 8
  call void @llvm.lifetime.start.p0(i64 16, ptr nonnull %2)
  store i64 119, ptr %2, align 8
  %4 = getelementptr inbounds nuw i8, ptr %2, i64 8
  store ptr inttoptr (i64 -2233785415175766016 to ptr), ptr %4, align 8
  call void @llvm.lifetime.start.p0(i64 8, ptr nonnull %3)
  store i64 %0, ptr %3, align 8
  %5 = call swiftcc { i64, ptr } @"$ss23CustomStringConvertibleP11descriptionSSvgTj"(ptr noalias nonnull swiftself %3, ptr nonnull @"$sSiN", ptr nonnull @"$sSis23CustomStringConvertiblesWP")
  %6 = extractvalue { i64, ptr } %5, 0
  %7 = extractvalue { i64, ptr } %5, 1
  call swiftcc void @"$sSS6appendyySSF"(i64 %6, ptr %7, ptr nonnull swiftself captures(none) dereferenceable(16) %2)
  call void @swift_bridgeObjectRelease(ptr %7) #5
  call void @llvm.lifetime.end.p0(i64 8, ptr nonnull %3)
  %8 = load i64, ptr %2, align 8
  %9 = load ptr, ptr %4, align 8
  call void @llvm.lifetime.end.p0(i64 16, ptr nonnull %2)
  %10 = insertvalue { i64, ptr } undef, i64 %8, 0
  %11 = insertvalue { i64, ptr } %10, ptr %9, 1
  ret { i64, ptr } %11
}

define internal swiftcc { i64, ptr } @"$s4null6WindowVs23CustomStringConvertibleAAsADP11descriptionSSvgTW"(ptr noalias swiftself captures(none) dereferenceable(8) %0, ptr %1, ptr %2) #1 {
  %4 = alloca %TSS, align 8
  call void @llvm.lifetime.start.p0(i64 16, ptr nonnull %4)
  store i64 119, ptr %4, align 8
  %5 = getelementptr inbounds nuw i8, ptr %4, i64 8
  store ptr inttoptr (i64 -2233785415175766016 to ptr), ptr %5, align 8
  %6 = call swiftcc { i64, ptr } @"$ss23CustomStringConvertibleP11descriptionSSvgTj"(ptr noalias nonnull swiftself %0, ptr nonnull @"$sSiN", ptr nonnull @"$sSis23CustomStringConvertiblesWP") #39
  %7 = extractvalue { i64, ptr } %6, 0
  %8 = extractvalue { i64, ptr } %6, 1
  call swiftcc void @"$sSS6appendyySSF"(i64 %7, ptr %8, ptr swiftself captures(none) dereferenceable(16) %4) #39
  call void @swift_bridgeObjectRelease(ptr %8) #5
  %9 = load i64, ptr %4, align 8
  %10 = load ptr, ptr %5, align 8
  call void @llvm.lifetime.end.p0(i64 16, ptr nonnull %4)
  %11 = insertvalue { i64, ptr } undef, i64 %9, 0
  %12 = insertvalue { i64, ptr } %11, ptr %10, 1
  ret { i64, ptr } %12
}

; Function Attrs: nounwind
define hidden swiftcc ptr @"$s4null8RegistryCACycfC"(ptr swiftself %0) #2 {
  %2 = tail call noalias ptr @swift_allocObject(ptr %0, i64 112, i64 15) #5
  tail call swiftcc void @swift_defaultActor_initialize(ptr %2) #5
  ret ptr %2
}

; Function Attrs: nounwind
define hidden swiftcc ptr @"$s4null8RegistryCACycfc"(ptr returned swiftself %0) local_unnamed_addr #2 {
  tail call swiftcc void @swift_defaultActor_initialize(ptr %0) #5
  ret ptr %0
}

define hidden swiftcc i64 @"$s4null8RegistryC15subscriberCount7forPathSiSS_tF"(i64 %0, ptr %1, ptr readnone swiftself captures(none) %2) #1 {
  %4 = tail call swiftcc i64 @"$sSS5countSivg"(i64 %0, ptr %1)
  ret i64 %4
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(none)
define hidden swiftcc void @"$s4null8RegistryC7stopAllyyF"(ptr readnone swiftself captures(none) %0) #0 {
  ret void
}

; Function Attrs: nounwind
define hidden swiftcc ptr @"$s4null8RegistryCfd"(ptr returned swiftself %0) local_unnamed_addr #2 {
  tail call swiftcc void @swift_defaultActor_destroy(ptr %0) #5
  ret ptr %0
}

; Function Attrs: nounwind
define hidden swiftcc void @"$s4null8RegistryCfD"(ptr swiftself %0) #2 {
  tail call swiftcc void @swift_defaultActor_destroy(ptr %0) #5
  tail call swiftcc void @swift_defaultActor_deallocate(ptr %0) #5
  ret void
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(none)
define hidden swiftcc { i64, i64 } @"$s4null8RegistryC15unownedExecutorScevg"(ptr swiftself %0) local_unnamed_addr #0 {
  %2 = ptrtoint ptr %0 to i64
  %3 = insertvalue { i64, i64 } undef, i64 %2, 0
  %4 = insertvalue { i64, i64 } %3, i64 0, 1
  ret { i64, i64 } %4
}

define internal swiftcc { i64, i64 } @"$s4null8RegistryCScAAAScA15unownedExecutorScevgTW"(ptr swiftself %0, ptr %1, ptr %2) #1 {
  %4 = ptrtoint ptr %0 to i64
  %5 = insertvalue { i64, i64 } undef, i64 %4, 0
  %6 = insertvalue { i64, i64 } %5, i64 0, 1
  ret { i64, i64 } %6
}

; Function Attrs: noinline presplitcoroutine
define internal swifttailcc void @"$s4null43$s4null10ShapeTests5SuitefMp_9generatorfMu_33_33B5CAB58C018CD4C6535CC4D1011521LL7Testing4TestVyYaYbF"(ptr noalias %0, ptr swiftasync %1) #3 {
  %3 = alloca %TSi, align 8
  %4 = call token @llvm.coro.id.async(i32 16, i32 16, i32 1, ptr nonnull @"$s4null43$s4null10ShapeTests5SuitefMp_9generatorfMu_33_33B5CAB58C018CD4C6535CC4D1011521LL7Testing4TestVyYaYbFTu")
  %5 = call ptr @llvm.coro.begin(token %4, ptr null)
  %6 = call swiftcc %swift.metadata_response @"$s7Testing14SourceLocationVMa"(i64 0) #40
  %7 = extractvalue %swift.metadata_response %6, 0
  %8 = getelementptr inbounds i8, ptr %7, i64 -8
  %9 = load ptr, ptr %8, align 8, !invariant.load !41, !dereferenceable !42
  %10 = getelementptr inbounds nuw i8, ptr %9, i64 64
  %11 = load i64, ptr %10, align 8, !invariant.load !41
  %12 = add i64 %11, 15
  %13 = and i64 %12, -16
  %14 = call swiftcc ptr @swift_task_alloc(i64 %13) #12
  call void @llvm.lifetime.start.p0(i64 -1, ptr %14)
  %15 = call swiftcc %swift.metadata_response @"$s7Testing14__SourceBoundsVMa"(i64 0) #40
  %16 = extractvalue %swift.metadata_response %15, 0
  %17 = getelementptr inbounds i8, ptr %16, i64 -8
  %18 = load ptr, ptr %17, align 8, !invariant.load !41, !dereferenceable !42
  %19 = getelementptr inbounds nuw i8, ptr %18, i64 64
  %20 = load i64, ptr %19, align 8, !invariant.load !41
  %21 = add i64 %20, 15
  %22 = and i64 %21, -16
  %23 = call swiftcc ptr @swift_task_alloc(i64 %22) #12
  call void @llvm.lifetime.start.p0(i64 -1, ptr %23)
  %24 = call swiftcc %swift.metadata_response @"$s7Testing14TimeLimitTraitV8DurationVMa"(i64 0) #40
  %25 = extractvalue %swift.metadata_response %24, 0
  %26 = getelementptr inbounds i8, ptr %25, i64 -8
  %27 = load ptr, ptr %26, align 8, !invariant.load !41, !dereferenceable !42
  %28 = getelementptr inbounds nuw i8, ptr %27, i64 64
  %29 = load i64, ptr %28, align 8, !invariant.load !41
  %30 = add i64 %29, 15
  %31 = and i64 %30, -16
  %32 = call swiftcc ptr @swift_task_alloc(i64 %31) #12
  call void @llvm.lifetime.start.p0(i64 -1, ptr %32)
  %33 = call ptr @llvm.coro.async.resume()
  %34 = call { ptr } (i32, ptr, ptr, ...) @llvm.coro.suspend.async.sl_p0s(i32 0, ptr %33, ptr nonnull @__swift_async_resume_get_context, ptr nonnull @"$s4null43$s4null10ShapeTests5SuitefMp_9generatorfMu_33_33B5CAB58C018CD4C6535CC4D1011521LL7Testing4TestVyYaYbF.1", ptr %33, i64 0, i64 0, ptr %1)
  %35 = extractvalue { ptr } %34, 0
  %36 = call ptr @__swift_instantiateConcreteTypeFromMangledNameV2(ptr nonnull @"$ss23_ContiguousArrayStorageCy7Testing10SuiteTrait_pGMd", ptr nonnull @"$ss23_ContiguousArrayStorageCy7Testing10SuiteTrait_pGMR") #41
  %37 = call noalias ptr @swift_allocObject(ptr %36, i64 72, i64 7) #5
  %38 = getelementptr inbounds nuw i8, ptr %37, i64 16
  store i64 1, ptr %38, align 8
  %39 = getelementptr inbounds nuw i8, ptr %37, i64 24
  store i64 2, ptr %39, align 8
  %40 = getelementptr inbounds nuw i8, ptr %37, i64 32
  call void @llvm.lifetime.start.p0(i64 8, ptr nonnull %3)
  store i64 1, ptr %3, align 8
  %41 = call ptr @"$sS2iSzsWl"() #40
  call swiftcc void @"$s7Testing14TimeLimitTraitV8DurationV7minutesyAExSzRzlFZ"(ptr noalias sret(%swift.opaque) %32, ptr noalias nonnull %3, ptr nonnull @"$sSiN", ptr %41)
  call void @llvm.lifetime.end.p0(i64 8, ptr nonnull %3)
  %42 = call swiftcc %swift.metadata_response @"$s7Testing14TimeLimitTraitVMa"(i64 0) #40
  %43 = extractvalue %swift.metadata_response %42, 0
  %44 = getelementptr inbounds nuw i8, ptr %37, i64 56
  store ptr %43, ptr %44, align 8
  %45 = getelementptr inbounds nuw i8, ptr %37, i64 64
  store ptr @"$s7Testing14TimeLimitTraitVAA05SuiteD0AAWP", ptr %45, align 8
  %46 = call ptr @__swift_allocate_boxed_opaque_existential_1(ptr nonnull %40) #5
  call swiftcc void @"$s7Testing5TraitPA2A09TimeLimitB0VRszrlE04timeD0yA2E8DurationVFZ"(ptr noalias sret(%swift.opaque) %46, ptr noalias %32)
  %47 = getelementptr inbounds nuw i8, ptr %27, i64 8
  %48 = load ptr, ptr %47, align 8, !invariant.load !41
  call void %48(ptr noalias %32, ptr %25) #5
  call swiftcc void @"$s7Testing14SourceLocationV17__uncheckedFileID8filePath4line6columnACSS_SSS2itcfC"(ptr noalias sret(%swift.opaque) %14, i64 3621868471390598510, ptr nonnull inttoptr (i64 -1296908709477780690 to ptr), i64 7379560801003258742, ptr nonnull inttoptr (i64 -1657324662872342412 to ptr), i64 17, i64 2)
  call swiftcc void @"$s7Testing14__SourceBoundsV21__uncheckedLowerBound05upperF0AcA0B8LocationV_Si4line_Si6columnttcfC"(ptr noalias sret(%swift.opaque) %23, ptr noalias %14, i64 59, i64 2)
  call swiftcc void @"$s7Testing4TestV6__type_11displayName6traits12sourceBoundsACxm_SSSgSayAA10SuiteTrait_pGAA08__SourceH0VtRi_zRi0_zlFZ"(ptr noalias sret(%swift.opaque) %0, ptr nonnull getelementptr inbounds nuw (i8, ptr @"$s4null10ShapeTestsVMf", i64 16), i64 435677128787, i64 -1945555039024054272, ptr %37, ptr noalias %23, ptr nonnull getelementptr inbounds nuw (i8, ptr @"$s4null10ShapeTestsVMf", i64 16))
  call void @swift_release(ptr %37) #5
  %49 = getelementptr inbounds nuw i8, ptr %18, i64 8
  %50 = load ptr, ptr %49, align 8, !invariant.load !41
  call void %50(ptr noalias %23, ptr %16) #5
  call void @llvm.lifetime.end.p0(i64 -1, ptr %32)
  call swiftcc void @swift_task_dealloc(ptr %32) #12
  call void @llvm.lifetime.end.p0(i64 -1, ptr %23)
  call swiftcc void @swift_task_dealloc(ptr %23) #12
  call void @llvm.lifetime.end.p0(i64 -1, ptr %14)
  call swiftcc void @swift_task_dealloc(ptr %14) #12
  %51 = getelementptr inbounds nuw i8, ptr %35, i64 8
  %52 = load ptr, ptr %51, align 8
  %53 = call i1 (ptr, i1, ...) @llvm.coro.end.async(ptr %5, i1 false, ptr nonnull @"$s4null43$s4null10ShapeTests5SuitefMp_9generatorfMu_33_33B5CAB58C018CD4C6535CC4D1011521LL7Testing4TestVyYaYbF.0", ptr %52, ptr %35) #42
  unreachable
}

define internal zeroext i1 @"$s4null52$s4null10ShapeTests5SuitefMp_17testContentRecordfMu_33_33B5CAB58C018CD4C6535CC4D1011521LLs6UInt32V4kind_AE9reserved1SbSv_S2VSgSutXC8accessorSu7contextSu9reserved2tvpfiSbSv_SVAHSutcfU_To"(ptr %0, ptr %1, ptr %2, i64 %3) #1 {
  %5 = call swiftcc i1 @"$s7Testing4TestV7__store_4into8asTypeAtSbACyYaYbc_SvSVtFZ"(ptr nonnull @"$s4null43$s4null10ShapeTests5SuitefMp_9generatorfMu_33_33B5CAB58C018CD4C6535CC4D1011521LL7Testing4TestVyYaYbFTu", ptr null, ptr %0, ptr %1) #39
  ret i1 %5
}

define internal swiftcc ptr @"$s4null52$s4null10ShapeTests5SuitefMp_17testContentRecordfMu_33_33B5CAB58C018CD4C6535CC4D1011521LLs6UInt32V4kind_AE9reserved1SbSv_S2VSgSutXC8accessorSu7contextSu9reserved2tvau"() #1 {
  ret ptr @"$s4null52$s4null10ShapeTests5SuitefMp_17testContentRecordfMu_33_33B5CAB58C018CD4C6535CC4D1011521LLs6UInt32V4kind_AE9reserved1SbSv_S2VSgSutXC8accessorSu7contextSu9reserved2tvp"
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(none)
define hidden swiftcc void @"$s4null10ShapeTestsVACycfC"() local_unnamed_addr #0 {
  ret void
}

; Function Attrs: noinline presplitcoroutine
define hidden swifttailcc void @"$s4null10ShapeTestsV5shapeyyYaKF"(ptr swiftasync %0) #3 {
  %2 = call token @llvm.coro.id.async(i32 16, i32 16, i32 0, ptr nonnull @"$s4null10ShapeTestsV5shapeyyYaKFTu")
  %3 = call ptr @llvm.coro.begin(token %2, ptr null)
  %4 = load i32, ptr @"$s4null10ShapeTestsV5shapeyyYaKFTf4d_nTu", align 8
  %5 = sext i32 %4 to i64
  %6 = add i64 %5, ptrtoint (ptr @"$s4null10ShapeTestsV5shapeyyYaKFTf4d_nTu" to i64)
  %7 = inttoptr i64 %6 to ptr
  %8 = load i32, ptr getelementptr inbounds nuw (i8, ptr @"$s4null10ShapeTestsV5shapeyyYaKFTf4d_nTu", i64 4), align 4
  %9 = zext i32 %8 to i64
  %10 = call swiftcc ptr @swift_task_alloc(i64 %9) #12
  call void @llvm.lifetime.start.p0(i64 -1, ptr %10)
  store ptr %0, ptr %10, align 8
  %11 = call ptr @llvm.coro.async.resume()
  %12 = getelementptr inbounds nuw i8, ptr %10, i64 8
  store ptr %11, ptr %12, align 8
  %13 = call { ptr, ptr } (i32, ptr, ptr, ...) @llvm.coro.suspend.async.sl_p0p0s(i32 256, ptr %11, ptr nonnull @__swift_async_resume_project_context, ptr nonnull @"$s4null10ShapeTestsV5shapeyyYaKF.0", ptr %7, ptr nonnull %10)
  %14 = extractvalue { ptr, ptr } %13, 0
  %15 = load ptr, ptr %14, align 8
  %16 = extractvalue { ptr, ptr } %13, 1
  call swiftcc void @swift_task_dealloc(ptr nonnull %10) #12
  call void @llvm.lifetime.end.p0(i64 -1, ptr nonnull %10)
  %17 = icmp eq ptr %16, null
  br i1 %17, label %18, label %22

18:                                               ; preds = %1
  %19 = getelementptr inbounds nuw i8, ptr %15, i64 8
  %20 = load ptr, ptr %19, align 8
  %21 = call i1 (ptr, i1, ...) @llvm.coro.end.async(ptr %3, i1 false, ptr nonnull @"$s4null10ShapeTestsV5shapeyyYaKF.0.2", ptr %20, ptr %15, ptr null) #42
  unreachable

22:                                               ; preds = %1
  %23 = getelementptr inbounds nuw i8, ptr %15, i64 8
  %24 = load ptr, ptr %23, align 8
  %25 = call i1 (ptr, i1, ...) @llvm.coro.end.async(ptr %3, i1 false, ptr nonnull @"$s4null10ShapeTestsV5shapeyyYaKF.0.1", ptr %24, ptr %15, ptr nonnull %16) #42
  unreachable
}

; Function Attrs: noinline presplitcoroutine
define internal swifttailcc void @"$s4null10ShapeTestsV09$s4null10bC47V5shape4TestfMp_25generator51037c1b14198448fMu_33_33B5CAB58C018CD4C6535CC4D1011521LL7Testing4TestVyYaYbFZ"(ptr noalias %0, ptr swiftasync %1) #3 {
  %3 = call token @llvm.coro.id.async(i32 16, i32 16, i32 1, ptr nonnull @"$s4null10ShapeTestsV09$s4null10bC47V5shape4TestfMp_25generator51037c1b14198448fMu_33_33B5CAB58C018CD4C6535CC4D1011521LL7Testing4TestVyYaYbFZTu")
  %4 = call ptr @llvm.coro.begin(token %3, ptr null)
  %5 = call swiftcc %swift.metadata_response @"$s7Testing14SourceLocationVMa"(i64 0) #40
  %6 = extractvalue %swift.metadata_response %5, 0
  %7 = getelementptr inbounds i8, ptr %6, i64 -8
  %8 = load ptr, ptr %7, align 8, !invariant.load !41, !dereferenceable !42
  %9 = getelementptr inbounds nuw i8, ptr %8, i64 64
  %10 = load i64, ptr %9, align 8, !invariant.load !41
  %11 = add i64 %10, 15
  %12 = and i64 %11, -16
  %13 = call swiftcc ptr @swift_task_alloc(i64 %12) #12
  call void @llvm.lifetime.start.p0(i64 -1, ptr %13)
  %14 = call swiftcc %swift.metadata_response @"$s7Testing14__SourceBoundsVMa"(i64 0) #40
  %15 = extractvalue %swift.metadata_response %14, 0
  %16 = getelementptr inbounds i8, ptr %15, i64 -8
  %17 = load ptr, ptr %16, align 8, !invariant.load !41, !dereferenceable !42
  %18 = getelementptr inbounds nuw i8, ptr %17, i64 64
  %19 = load i64, ptr %18, align 8, !invariant.load !41
  %20 = add i64 %19, 15
  %21 = and i64 %20, -16
  %22 = call swiftcc ptr @swift_task_alloc(i64 %21) #12
  call void @llvm.lifetime.start.p0(i64 -1, ptr %22)
  %23 = call ptr @llvm.coro.async.resume()
  %24 = call { ptr } (i32, ptr, ptr, ...) @llvm.coro.suspend.async.sl_p0s(i32 0, ptr %23, ptr nonnull @__swift_async_resume_get_context, ptr nonnull @"$s4null10ShapeTestsV09$s4null10bC47V5shape4TestfMp_25generator51037c1b14198448fMu_33_33B5CAB58C018CD4C6535CC4D1011521LL7Testing4TestVyYaYbFZ.1", ptr %23, i64 0, i64 0, ptr %1)
  %25 = extractvalue { ptr } %24, 0
  %26 = or i64 sub (i64 ptrtoint (ptr @".str.61.a throwing closure parameter in a local async throws function" to i64), i64 32), -9223372036854775808
  call swiftcc void @"$s7Testing14SourceLocationV17__uncheckedFileID8filePath4line6columnACSS_SSS2itcfC"(ptr noalias sret(%swift.opaque) %13, i64 3621868471390598510, ptr nonnull inttoptr (i64 -1296908709477780690 to ptr), i64 7379560801003258742, ptr nonnull inttoptr (i64 -1657324662872342412 to ptr), i64 21, i64 6)
  call swiftcc void @"$s7Testing14__SourceBoundsV21__uncheckedLowerBound05upperF0AcA0B8LocationV_Si4line_Si6columnttcfC"(ptr noalias sret(%swift.opaque) %22, ptr noalias %13, i64 42, i64 6)
  call swiftcc void @"$s7Testing4TestV10__function5named2in02xcB18CompatibleSelector11displayName6traits12sourceBounds10parameters12testFunctionACSS_xmSg10ObjectiveC0H0VSgSSSgSayAA0B5Trait_pGAA08__SourceM0VSaySS05firstJ0_AR06secondJ0ypXp4typetGyyYaYbKctRi_zRi0_zlFZ"(ptr noalias sret(%swift.opaque) %0, i64 11584890187376755, ptr nonnull inttoptr (i64 -1801439850948198400 to ptr), i64 ptrtoint (ptr getelementptr inbounds nuw (i8, ptr @"$s4null10ShapeTestsVMf", i64 16) to i64), i64 0, i64 -3458764513820540867, i64 %26, ptr nonnull @_swiftEmptyArrayStorage, ptr noalias %22, ptr nonnull @_swiftEmptyArrayStorage, ptr nonnull @"$s4null10ShapeTestsV09$s4null10bC47V5shape4TestfMp_25generator51037c1b14198448fMu_33_33B5CAB58C018CD4C6535CC4D1011521LL7Testing4TestVyYaYbFZyyYaYbKcfu_Tf4d_nTu", ptr null, ptr nonnull getelementptr inbounds nuw (i8, ptr @"$s4null10ShapeTestsVMf", i64 16))
  %27 = getelementptr inbounds nuw i8, ptr %17, i64 8
  %28 = load ptr, ptr %27, align 8, !invariant.load !41
  call void %28(ptr noalias %22, ptr %15) #5
  call void @llvm.lifetime.end.p0(i64 -1, ptr %22)
  call swiftcc void @swift_task_dealloc(ptr %22) #12
  call void @llvm.lifetime.end.p0(i64 -1, ptr %13)
  call swiftcc void @swift_task_dealloc(ptr %13) #12
  %29 = getelementptr inbounds nuw i8, ptr %25, i64 8
  %30 = load ptr, ptr %29, align 8
  %31 = call i1 (ptr, i1, ...) @llvm.coro.end.async(ptr %4, i1 false, ptr nonnull @"$s4null10ShapeTestsV09$s4null10bC47V5shape4TestfMp_25generator51037c1b14198448fMu_33_33B5CAB58C018CD4C6535CC4D1011521LL7Testing4TestVyYaYbFZ.0", ptr %30, ptr %25) #42
  unreachable
}

; Function Attrs: noinline presplitcoroutine
define internal swifttailcc void @"$s4null10ShapeTestsV09$s4null10bC55V5shape4TestfMp_33testContentRecord51037c1b14198448fMu_33_33B5CAB58C018CD4C6535CC4D1011521LLs6UInt32V4kind_AG9reserved1SbSv_S2VSgSutXC8accessorSu7contextSu9reserved2tvpZfiSbSv_SVAJSutcfU_7Testing4TestVyYaYbcfu_"(ptr noalias %0, ptr swiftasync %1) #3 {
  %3 = call token @llvm.coro.id.async(i32 16, i32 16, i32 1, ptr nonnull @"$s4null10ShapeTestsV09$s4null10bC55V5shape4TestfMp_33testContentRecord51037c1b14198448fMu_33_33B5CAB58C018CD4C6535CC4D1011521LLs6UInt32V4kind_AG9reserved1SbSv_S2VSgSutXC8accessorSu7contextSu9reserved2tvpZfiSbSv_SVAJSutcfU_7Testing4TestVyYaYbcfu_Tu")
  %4 = call ptr @llvm.coro.begin(token %3, ptr null)
  %5 = load i32, ptr getelementptr inbounds nuw (i8, ptr @"$s4null10ShapeTestsV09$s4null10bC47V5shape4TestfMp_25generator51037c1b14198448fMu_33_33B5CAB58C018CD4C6535CC4D1011521LL7Testing4TestVyYaYbFZTu", i64 4), align 4
  %6 = zext i32 %5 to i64
  %7 = call swiftcc ptr @swift_task_alloc(i64 %6) #12
  call void @llvm.lifetime.start.p0(i64 -1, ptr %7)
  store ptr %1, ptr %7, align 8
  %8 = call ptr @llvm.coro.async.resume()
  %9 = getelementptr inbounds nuw i8, ptr %7, i64 8
  store ptr %8, ptr %9, align 8
  %10 = call { ptr } (i32, ptr, ptr, ...) @llvm.coro.suspend.async.sl_p0s(i32 0, ptr %8, ptr nonnull @__swift_async_resume_project_context, ptr nonnull @"$s4null10ShapeTestsV09$s4null10bC55V5shape4TestfMp_33testContentRecord51037c1b14198448fMu_33_33B5CAB58C018CD4C6535CC4D1011521LLs6UInt32V4kind_AG9reserved1SbSv_S2VSgSutXC8accessorSu7contextSu9reserved2tvpZfiSbSv_SVAJSutcfU_7Testing4TestVyYaYbcfu_.0", ptr nonnull @"$s4null10ShapeTestsV09$s4null10bC47V5shape4TestfMp_25generator51037c1b14198448fMu_33_33B5CAB58C018CD4C6535CC4D1011521LL7Testing4TestVyYaYbFZ", ptr %0, ptr nonnull %7)
  %11 = extractvalue { ptr } %10, 0
  %12 = load ptr, ptr %11, align 8
  call swiftcc void @swift_task_dealloc(ptr nonnull %7) #12
  call void @llvm.lifetime.end.p0(i64 -1, ptr nonnull %7)
  %13 = getelementptr inbounds nuw i8, ptr %12, i64 8
  %14 = load ptr, ptr %13, align 8
  %15 = call i1 (ptr, i1, ...) @llvm.coro.end.async(ptr %4, i1 false, ptr nonnull @"$s4null10ShapeTestsV09$s4null10bC55V5shape4TestfMp_33testContentRecord51037c1b14198448fMu_33_33B5CAB58C018CD4C6535CC4D1011521LLs6UInt32V4kind_AG9reserved1SbSv_S2VSgSutXC8accessorSu7contextSu9reserved2tvpZfiSbSv_SVAJSutcfU_7Testing4TestVyYaYbcfu_.0.15", ptr %14, ptr %12) #42
  unreachable
}

define internal zeroext i1 @"$s4null10ShapeTestsV09$s4null10bC55V5shape4TestfMp_33testContentRecord51037c1b14198448fMu_33_33B5CAB58C018CD4C6535CC4D1011521LLs6UInt32V4kind_AG9reserved1SbSv_S2VSgSutXC8accessorSu7contextSu9reserved2tvpZfiSbSv_SVAJSutcfU_To"(ptr %0, ptr %1, ptr %2, i64 %3) #1 {
  %5 = call swiftcc i1 @"$s7Testing4TestV7__store_4into8asTypeAtSbACyYaYbc_SvSVtFZ"(ptr nonnull @"$s4null10ShapeTestsV09$s4null10bC55V5shape4TestfMp_33testContentRecord51037c1b14198448fMu_33_33B5CAB58C018CD4C6535CC4D1011521LLs6UInt32V4kind_AG9reserved1SbSv_S2VSgSutXC8accessorSu7contextSu9reserved2tvpZfiSbSv_SVAJSutcfU_7Testing4TestVyYaYbcfu_Tu", ptr null, ptr %0, ptr %1) #39
  ret i1 %5
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(i64 immarg, ptr captures(none)) #4

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(i64 immarg, ptr captures(none)) #4

declare swiftcc void @"$sSS6appendyySSF"(i64, ptr, ptr swiftself captures(none) dereferenceable(16)) local_unnamed_addr #1

declare swiftcc { i64, ptr } @"$ss23CustomStringConvertibleP11descriptionSSvgTj"(ptr noalias swiftself, ptr, ptr) local_unnamed_addr #1

; Function Attrs: nounwind
declare void @swift_bridgeObjectRelease(ptr) local_unnamed_addr #5

; Function Attrs: nounwind
declare ptr @swift_allocObject(ptr, i64, i64) local_unnamed_addr #5

; Function Attrs: nounwind
declare swiftcc void @swift_defaultActor_initialize(ptr) local_unnamed_addr #5

declare swiftcc i64 @"$sSS5countSivg"(i64, ptr) local_unnamed_addr #1

; Function Attrs: nounwind
declare swiftcc void @swift_defaultActor_destroy(ptr) local_unnamed_addr #5

; Function Attrs: nounwind
declare swiftcc void @swift_defaultActor_deallocate(ptr) local_unnamed_addr #5

; Function Attrs: nounwind
declare token @llvm.coro.id.async(i32, i32, i32, ptr) #5

; Function Attrs: nounwind
declare ptr @llvm.coro.begin(token, ptr writeonly) #5

define internal swiftcc ptr @"$s4null10ShapeTestsV09$s4null10bC55V5shape4TestfMp_33testContentRecord51037c1b14198448fMu_33_33B5CAB58C018CD4C6535CC4D1011521LLs6UInt32V4kind_AG9reserved1SbSv_S2VSgSutXC8accessorSu7contextSu9reserved2tvau"() #1 {
  ret ptr @"$s4null10ShapeTestsV09$s4null10bC55V5shape4TestfMp_33testContentRecord51037c1b14198448fMu_33_33B5CAB58C018CD4C6535CC4D1011521LLs6UInt32V4kind_AG9reserved1SbSv_S2VSgSutXC8accessorSu7contextSu9reserved2tvpZ"
}

; Function Attrs: noinline presplitcoroutine
define internal swifttailcc void @"$s4null10ShapeTestsV5shapeyyYaKF7windowsL_2ofs10ArraySliceVyAA6WindowVGyyKXE_tYaKF"(ptr swiftasync %0, ptr %1, ptr %2, ptr %3, ptr %4) #3 {
  %6 = alloca %TSS, align 8
  %7 = alloca %Ts11_StringGutsV, align 8
  %8 = alloca %TSi, align 8
  %9 = alloca %TSi, align 8
  %10 = alloca swifterror ptr, align 8
  %11 = alloca ptr, align 8
  %12 = tail call token @llvm.coro.id.async(i32 16, i32 16, i32 0, ptr nonnull @"$s4null10ShapeTestsV5shapeyyYaKF7windowsL_2ofs10ArraySliceVyAA6WindowVGyyKXE_tYaKFTu")
  %13 = tail call ptr @llvm.coro.begin(token %12, ptr null)
  store ptr null, ptr %10, align 8
  %14 = tail call ptr @llvm.coro.async.resume()
  %15 = tail call { ptr } (i32, ptr, ptr, ...) @llvm.coro.suspend.async.sl_p0s(i32 0, ptr %14, ptr nonnull @__swift_async_resume_get_context, ptr nonnull @"$s4null10ShapeTestsV5shapeyyYaKF7windowsL_2ofs10ArraySliceVyAA6WindowVGyyKXE_tYaKF.1", ptr %14, i64 0, i64 0, ptr %0)
  %16 = extractvalue { ptr } %15, 0
  %17 = getelementptr inbounds nuw i8, ptr %3, i64 16
  %18 = load ptr, ptr %17, align 8
  %19 = getelementptr inbounds nuw i8, ptr %18, i64 16
  %20 = getelementptr inbounds nuw i8, ptr %18, i64 24
  tail call void @os_unfair_lock_lock(ptr nonnull %20)
  %21 = load ptr, ptr %19, align 8
  %22 = tail call ptr @swift_bridgeObjectRetain(ptr returned %21) #5
  tail call void @os_unfair_lock_unlock(ptr nonnull %20)
  %23 = getelementptr inbounds nuw i8, ptr %21, i64 16
  %24 = load i64, ptr %23, align 8, !range !43
  tail call void @swift_bridgeObjectRelease(ptr %21) #5
  call swiftcc void %1(ptr swiftself %2, ptr noalias nonnull swifterror captures(none) dereferenceable(8) %10)
  %25 = load ptr, ptr %10, align 8
  %26 = icmp eq ptr %25, null
  br i1 %26, label %27, label %124

27:                                               ; preds = %5
  %28 = add nuw nsw i64 %24, 1
  %29 = load i32, ptr getelementptr inbounds nuw (i8, ptr @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLC17waitForEventCount_6withinSbSi_s8DurationVtYaFAA6WindowV_Tg5Tu", i64 4), align 4
  %30 = zext i32 %29 to i64
  %31 = tail call swiftcc ptr @swift_task_alloc(i64 %30) #12
  tail call void @llvm.lifetime.start.p0(i64 -1, ptr %31)
  store ptr %16, ptr %31, align 8
  %32 = tail call ptr @llvm.coro.async.resume()
  %33 = getelementptr inbounds nuw i8, ptr %31, i64 8
  store ptr %32, ptr %33, align 8
  %34 = tail call { ptr, i1 } (i32, ptr, ptr, ...) @llvm.coro.suspend.async.sl_p0i1s(i32 0, ptr %32, ptr nonnull @__swift_async_resume_project_context, ptr nonnull @"$s4null10ShapeTestsV5shapeyyYaKF7windowsL_2ofs10ArraySliceVyAA6WindowVGyyKXE_tYaKF.0.5", ptr nonnull @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLC17waitForEventCount_6withinSbSi_s8DurationVtYaFAA6WindowV_Tg5", ptr nonnull %31, i64 %28, i64 2000000000000000000, i64 0, ptr nonnull %3)
  %35 = extractvalue { ptr, i1 } %34, 0
  %36 = load ptr, ptr %35, align 8
  %37 = extractvalue { ptr, i1 } %34, 1
  tail call swiftcc void @swift_task_dealloc(ptr nonnull %31) #12
  tail call void @llvm.lifetime.end.p0(i64 -1, ptr nonnull %31)
  %38 = tail call ptr @llvm.coro.async.resume()
  %39 = tail call { ptr } (i32, ptr, ptr, ...) @llvm.coro.suspend.async.sl_p0s(i32 0, ptr %38, ptr nonnull @__swift_async_resume_get_context, ptr nonnull @"$s4null10ShapeTestsV5shapeyyYaKF7windowsL_2ofs10ArraySliceVyAA6WindowVGyyKXE_tYaKF.1", ptr %38, i64 0, i64 0, ptr %36)
  %40 = extractvalue { ptr } %39, 0
  br i1 %37, label %75, label %41

41:                                               ; preds = %27
  %42 = tail call ptr @__swift_instantiateConcreteTypeFromMangledNameV2(ptr nonnull @"$ss23_ContiguousArrayStorageCyypGMd", ptr nonnull @"$ss23_ContiguousArrayStorageCyypGMR") #41
  %43 = tail call noalias ptr @swift_allocObject(ptr %42, i64 64, i64 7) #5
  %44 = getelementptr inbounds nuw i8, ptr %43, i64 16
  store i64 1, ptr %44, align 8
  %45 = getelementptr inbounds nuw i8, ptr %43, i64 24
  store i64 2, ptr %45, align 8
  %46 = getelementptr inbounds nuw i8, ptr %43, i64 32
  %47 = load ptr, ptr %4, align 8
  %48 = getelementptr inbounds nuw i8, ptr %47, i64 96
  %49 = load ptr, ptr %48, align 8, !invariant.load !41
  %50 = ptrtoint ptr %4 to i64
  %51 = tail call ptr @llvm.coro.async.resume()
  %52 = tail call { ptr } (i32, ptr, ptr, ...) @llvm.coro.suspend.async.sl_p0s(i32 0, ptr %51, ptr nonnull @__swift_async_resume_get_context, ptr nonnull @"$s4null10ShapeTestsV5shapeyyYaKF7windowsL_2ofs10ArraySliceVyAA6WindowVGyyKXE_tYaKF.1", ptr %51, i64 %50, i64 0, ptr %40)
  %53 = extractvalue { ptr } %52, 0
  %54 = tail call swiftcc i64 %49(i64 1953460082, ptr nonnull inttoptr (i64 -2017612633061982208 to ptr), ptr nonnull swiftself %4)
  %55 = tail call ptr @llvm.coro.async.resume()
  %56 = tail call { ptr } (i32, ptr, ptr, ...) @llvm.coro.suspend.async.sl_p0s(i32 0, ptr %55, ptr nonnull @__swift_async_resume_get_context, ptr nonnull @"$s4null10ShapeTestsV5shapeyyYaKF7windowsL_2ofs10ArraySliceVyAA6WindowVGyyKXE_tYaKF.1", ptr %55, i64 0, i64 0, ptr %53)
  %57 = extractvalue { ptr } %56, 0
  tail call void @os_unfair_lock_lock(ptr nonnull %20)
  %58 = load ptr, ptr %19, align 8
  %59 = tail call ptr @swift_bridgeObjectRetain(ptr returned %58) #5
  tail call void @os_unfair_lock_unlock(ptr nonnull %20)
  %60 = getelementptr inbounds nuw i8, ptr %58, i64 16
  %61 = load i64, ptr %60, align 8, !range !43
  tail call void @swift_bridgeObjectRelease(ptr %58) #5
  call void @llvm.lifetime.start.p0(i64 16, ptr nonnull %6)
  call void @llvm.lifetime.start.p0(i64 16, ptr nonnull %7)
  store i64 0, ptr %7, align 8
  %62 = getelementptr inbounds nuw i8, ptr %7, i64 8
  store ptr inttoptr (i64 -2305843009213693952 to ptr), ptr %62, align 8
  call swiftcc void @"$ss11_StringGutsV4growyySiF"(i64 27, ptr nonnull swiftself captures(none) dereferenceable(16) %7)
  %63 = load ptr, ptr %62, align 8
  tail call void @swift_bridgeObjectRelease(ptr %63) #5
  call void @llvm.lifetime.end.p0(i64 16, ptr nonnull %7)
  store i64 7234318610140979823, ptr %6, align 8
  %64 = getelementptr inbounds nuw i8, ptr %6, i64 8
  store ptr inttoptr (i64 -1657324662872342496 to ptr), ptr %64, align 8
  call void @llvm.lifetime.start.p0(i64 8, ptr nonnull %8)
  store i64 %61, ptr %8, align 8
  %65 = call swiftcc { i64, ptr } @"$ss23CustomStringConvertibleP11descriptionSSvgTj"(ptr noalias nonnull swiftself %8, ptr nonnull @"$sSiN", ptr nonnull @"$sSis23CustomStringConvertiblesWP")
  %66 = extractvalue { i64, ptr } %65, 0
  %67 = extractvalue { i64, ptr } %65, 1
  call swiftcc void @"$sSS6appendyySSF"(i64 %66, ptr %67, ptr nonnull swiftself captures(none) dereferenceable(16) %6)
  call void @swift_bridgeObjectRelease(ptr %67) #5
  call void @llvm.lifetime.end.p0(i64 8, ptr nonnull %8)
  call swiftcc void @"$sSS6appendyySSF"(i64 8242558609732608044, ptr nonnull inttoptr (i64 -1297001012470128023 to ptr), ptr nonnull swiftself captures(none) dereferenceable(16) %6)
  call void @llvm.lifetime.start.p0(i64 8, ptr nonnull %9)
  store i64 %54, ptr %9, align 8
  %68 = call swiftcc { i64, ptr } @"$ss23CustomStringConvertibleP11descriptionSSvgTj"(ptr noalias nonnull swiftself %9, ptr nonnull @"$sSiN", ptr nonnull @"$sSis23CustomStringConvertiblesWP")
  %69 = extractvalue { i64, ptr } %68, 0
  %70 = extractvalue { i64, ptr } %68, 1
  call swiftcc void @"$sSS6appendyySSF"(i64 %69, ptr %70, ptr nonnull swiftself captures(none) dereferenceable(16) %6)
  call void @swift_bridgeObjectRelease(ptr %70) #5
  call void @llvm.lifetime.end.p0(i64 8, ptr nonnull %9)
  %71 = load i64, ptr %6, align 8
  %72 = load ptr, ptr %64, align 8
  call void @llvm.lifetime.end.p0(i64 16, ptr nonnull %6)
  %73 = getelementptr inbounds nuw i8, ptr %43, i64 56
  store ptr @"$sSSN", ptr %73, align 8
  store i64 %71, ptr %46, align 8
  %74 = getelementptr inbounds nuw i8, ptr %43, i64 40
  store ptr %72, ptr %74, align 8
  call swiftcc void @"$ss5print_9separator10terminatoryypd_S2StF"(ptr %43, i64 32, ptr nonnull inttoptr (i64 -2233785415175766016 to ptr), i64 10, ptr nonnull inttoptr (i64 -2233785415175766016 to ptr))
  call void @swift_release(ptr %43) #5
  br label %75

75:                                               ; preds = %27, %41
  %76 = phi ptr [ %40, %27 ], [ %57, %41 ]
  %77 = call swiftcc %swift.metadata_response @"$s7Testing12__ExpressionVMa"(i64 0) #40
  %78 = extractvalue %swift.metadata_response %77, 0
  %79 = getelementptr inbounds i8, ptr %78, i64 -8
  %80 = load ptr, ptr %79, align 8, !invariant.load !41, !dereferenceable !42
  %81 = getelementptr inbounds nuw i8, ptr %80, i64 64
  %82 = load i64, ptr %81, align 8, !invariant.load !41
  %83 = add i64 %82, 15
  %84 = and i64 %83, -16
  %85 = call swiftcc ptr @swift_task_alloc(i64 %84) #12
  call void @llvm.lifetime.start.p0(i64 -1, ptr %85)
  call swiftcc void @"$s7Testing12__ExpressionV16__fromSyntaxNodeyACSSFZ"(ptr noalias sret(%swift.opaque) %85, i64 7310016704424994148, ptr nonnull inttoptr (i64 -1657324662872342428 to ptr))
  %86 = call swiftcc %swift.metadata_response @"$s7Testing14SourceLocationVMa"(i64 0) #40
  %87 = extractvalue %swift.metadata_response %86, 0
  %88 = getelementptr inbounds i8, ptr %87, i64 -8
  %89 = load ptr, ptr %88, align 8, !invariant.load !41, !dereferenceable !42
  %90 = getelementptr inbounds nuw i8, ptr %89, i64 64
  %91 = load i64, ptr %90, align 8, !invariant.load !41
  %92 = add i64 %91, 15
  %93 = and i64 %92, -16
  %94 = call swiftcc ptr @swift_task_alloc(i64 %93) #12
  call void @llvm.lifetime.start.p0(i64 -1, ptr %94)
  call swiftcc void @"$s7Testing14SourceLocationV6__here6fileID0E4Path4line6columnACSS_SSS2itFZ"(ptr noalias sret(%swift.opaque) %94, i64 3621868471390598510, ptr nonnull inttoptr (i64 -1296908709477780690 to ptr), i64 7379560801003258742, ptr nonnull inttoptr (i64 -1657324662872342412 to ptr), i64 35, i64 17)
  %95 = call swiftcc { i64, i8 } @"$s7Testing12__checkValue_10expression0D25WithCapturedRuntimeValues26mismatchedErrorDescription10difference0i13ExitConditionK08comments10isRequired14sourceLocations6ResultOyyts0J0_pGSb_AA12__ExpressionVAPSgyXKSSSgyXKARyXKARyXKSayAA7CommentVGyXKSbAA06SourceS0VtF"(i1 %37, ptr noalias %85, ptr nonnull @"$s4null10ShapeTestsV5shapeyyYaKF7windowsL_2ofs10ArraySliceVyAA6WindowVGyyKXE_tYaKF7Testing12__ExpressionVSgyXEfu0_", ptr null, ptr nonnull @"$s4null10ShapeTestsV5shapeyyYaKF7windowsL_2ofs10ArraySliceVyAA6WindowVGyyKXE_tYaKFSSSgyXEfu1_", ptr null, ptr nonnull @"$s4null10ShapeTestsV5shapeyyYaKF7windowsL_2ofs10ArraySliceVyAA6WindowVGyyKXE_tYaKFSSSgyXEfu2_", ptr null, ptr nonnull @"$s4null10ShapeTestsV5shapeyyYaKF7windowsL_2ofs10ArraySliceVyAA6WindowVGyyKXE_tYaKFSSSgyXEfu3_", ptr null, ptr nonnull @"$s4null10ShapeTestsV5shapeyyYaKF7windowsL_2ofs10ArraySliceVyAA6WindowVGyyKXE_tYaKFSay7Testing7CommentVGyXEfu4_", ptr null, i1 true, ptr noalias %94)
  %96 = extractvalue { i64, i8 } %95, 1
  %97 = getelementptr inbounds nuw i8, ptr %89, i64 8
  %98 = load ptr, ptr %97, align 8, !invariant.load !41
  call void %98(ptr noalias %94, ptr %87) #5
  %99 = getelementptr inbounds nuw i8, ptr %80, i64 8
  %100 = load ptr, ptr %99, align 8, !invariant.load !41
  call void %100(ptr noalias %85, ptr %78) #5
  call void @llvm.lifetime.end.p0(i64 -1, ptr %94)
  call swiftcc void @swift_task_dealloc(ptr %94) #12
  call void @llvm.lifetime.end.p0(i64 -1, ptr %85)
  call swiftcc void @swift_task_dealloc(ptr %85) #12
  %101 = icmp eq i8 %96, 1
  br i1 %101, label %113, label %102

102:                                              ; preds = %75
  call void @os_unfair_lock_lock(ptr nonnull %20)
  %103 = load ptr, ptr %19, align 8
  %104 = call ptr @swift_bridgeObjectRetain(ptr returned %103) #5
  call void @os_unfair_lock_unlock(ptr nonnull %20)
  %105 = call swiftcc { ptr, ptr, i64, i64 } @"$sSlsE9dropFirsty11SubSequenceQzSiFSay4null6WindowVG_Tg5"(i64 %24, ptr %103)
  %106 = extractvalue { ptr, ptr, i64, i64 } %105, 0
  %107 = extractvalue { ptr, ptr, i64, i64 } %105, 1
  %108 = extractvalue { ptr, ptr, i64, i64 } %105, 2
  %109 = extractvalue { ptr, ptr, i64, i64 } %105, 3
  %110 = getelementptr inbounds nuw i8, ptr %76, i64 8
  %111 = load ptr, ptr %110, align 8
  %112 = call i1 (ptr, i1, ...) @llvm.coro.end.async(ptr %13, i1 false, ptr nonnull @"$s4null10ShapeTestsV5shapeyyYaKF7windowsL_2ofs10ArraySliceVyAA6WindowVGyyKXE_tYaKF.0.6", ptr %111, ptr %76, ptr %106, ptr %107, i64 %108, i64 %109, ptr null) #42
  unreachable

113:                                              ; preds = %75
  %114 = extractvalue { i64, i8 } %95, 0
  %115 = inttoptr i64 %114 to ptr
  call void @llvm.lifetime.start.p0(i64 8, ptr nonnull %11)
  store ptr %115, ptr %11, align 8
  %116 = call swiftcc i1 @"$ss042_stdlib_isOSVersionAtLeastOrVariantVersiondE0yBi1_Bw_BwBwBwBwBwtF"(i64 15, i64 0, i64 0, i64 18, i64 0, i64 0)
  br i1 %116, label %117, label %119

117:                                              ; preds = %113
  %118 = call ptr @__swift_instantiateConcreteTypeFromMangledNameV2(ptr nonnull @"$ss5Error_pMd", ptr nonnull @"$ss5Error_pMR") #41
  call swiftcc void @swift_willThrowTypedImpl(ptr noalias nonnull %11, ptr %118, ptr nonnull @"$ss5ErrorWS")
  br label %119

119:                                              ; preds = %113, %117
  call void @llvm.lifetime.end.p0(i64 8, ptr nonnull %11)
  %120 = call ptr @__swift_instantiateConcreteTypeFromMangledNameV2(ptr nonnull @"$ss5Error_pMd", ptr nonnull @"$ss5Error_pMR") #41
  %121 = call swiftcc { ptr, ptr } @swift_allocError(ptr %120, ptr nonnull @"$ss5ErrorWS", ptr null, i1 false) #5
  %122 = extractvalue { ptr, ptr } %121, 0
  %123 = extractvalue { ptr, ptr } %121, 1
  store ptr %115, ptr %123, align 8
  br label %125

124:                                              ; preds = %5
  store ptr null, ptr %10, align 8
  br label %125

125:                                              ; preds = %119, %124
  %126 = phi ptr [ %16, %124 ], [ %76, %119 ]
  %127 = phi ptr [ %25, %124 ], [ %122, %119 ]
  %128 = getelementptr inbounds nuw i8, ptr %126, i64 8
  %129 = load ptr, ptr %128, align 8
  %130 = call i1 (ptr, i1, ...) @llvm.coro.end.async(ptr %13, i1 false, ptr nonnull @"$s4null10ShapeTestsV5shapeyyYaKF7windowsL_2ofs10ArraySliceVyAA6WindowVGyyKXE_tYaKF.0", ptr %129, ptr %126, ptr undef, ptr undef, i64 undef, i64 undef, ptr %127) #42
  unreachable
  uselistorder label %125, { 1, 0 }
}

; Function Attrs: noinline nounwind
define internal swifttailcc void @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLC17waitForEventCount_6withinSbSi_s8DurationVtYaFAA6WindowV_Tg5"(ptr swiftasync initializes((56, 152)) %0, i64 %1, i64 %2, i64 %3, ptr swiftself %4) #6 {
  %6 = tail call token @llvm.coro.id.async(i32 16, i32 16, i32 0, ptr nonnull @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLC17waitForEventCount_6withinSbSi_s8DurationVtYaFAA6WindowV_Tg5Tu")
  %7 = tail call noalias nonnull ptr @llvm.coro.begin(token %6, ptr null)
  %8 = getelementptr inbounds nuw i8, ptr %0, i64 80
  store ptr %4, ptr %8, align 8
  %9 = getelementptr inbounds nuw i8, ptr %0, i64 72
  store i64 %3, ptr %9, align 8
  %10 = getelementptr inbounds nuw i8, ptr %0, i64 64
  store i64 %2, ptr %10, align 8
  %11 = getelementptr inbounds nuw i8, ptr %0, i64 56
  store i64 %1, ptr %11, align 8
  %12 = tail call swiftcc %swift.metadata_response @"$ss15ContinuousClockVMa"(i64 0) #40
  %13 = extractvalue %swift.metadata_response %12, 0
  %14 = getelementptr inbounds nuw i8, ptr %0, i64 88
  store ptr %13, ptr %14, align 8
  %15 = getelementptr inbounds i8, ptr %13, i64 -8
  %16 = load ptr, ptr %15, align 8, !invariant.load !41, !dereferenceable !42
  %17 = getelementptr inbounds nuw i8, ptr %0, i64 96
  store ptr %16, ptr %17, align 8
  %18 = getelementptr inbounds nuw i8, ptr %16, i64 64
  %19 = load i64, ptr %18, align 8, !invariant.load !41
  %20 = add i64 %19, 15
  %21 = and i64 %20, -16
  %22 = tail call swiftcc ptr @swift_task_alloc(i64 %21) #12
  %23 = getelementptr inbounds nuw i8, ptr %0, i64 104
  store ptr %22, ptr %23, align 8
  tail call void @llvm.lifetime.start.p0(i64 -1, ptr %22)
  %24 = tail call swiftcc %swift.metadata_response @"$ss15ContinuousClockV7InstantVMa"(i64 0) #40
  %25 = extractvalue %swift.metadata_response %24, 0
  %26 = getelementptr inbounds nuw i8, ptr %0, i64 112
  store ptr %25, ptr %26, align 8
  %27 = getelementptr inbounds i8, ptr %25, i64 -8
  %28 = load ptr, ptr %27, align 8, !invariant.load !41, !dereferenceable !42
  %29 = getelementptr inbounds nuw i8, ptr %0, i64 120
  store ptr %28, ptr %29, align 8
  %30 = getelementptr inbounds nuw i8, ptr %28, i64 64
  %31 = load i64, ptr %30, align 8, !invariant.load !41
  %32 = add i64 %31, 15
  %33 = and i64 %32, -16
  %34 = tail call swiftcc ptr @swift_task_alloc(i64 %33) #12
  %35 = getelementptr inbounds nuw i8, ptr %0, i64 128
  store ptr %34, ptr %35, align 8
  tail call void @llvm.lifetime.start.p0(i64 -1, ptr %34)
  %36 = tail call swiftcc ptr @swift_task_alloc(i64 %33) #12
  %37 = getelementptr inbounds nuw i8, ptr %0, i64 136
  store ptr %36, ptr %37, align 8
  tail call void @llvm.lifetime.start.p0(i64 -1, ptr %36)
  %38 = tail call swiftcc ptr @swift_task_alloc(i64 %33) #12
  %39 = getelementptr inbounds nuw i8, ptr %0, i64 144
  store ptr %38, ptr %39, align 8
  tail call void @llvm.lifetime.start.p0(i64 -1, ptr %38)
  musttail call swifttailcc void @swift_task_switch(ptr swiftasync %0, ptr nonnull @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLC17waitForEventCount_6withinSbSi_s8DurationVtYaFAA6WindowV_Tg5TY0_", i64 0, i64 0) #5
  ret void
}

; Function Attrs: noinline
define internal swifttailcc void @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLC17waitForEventCount_6withinSbSi_s8DurationVtYaFAA6WindowV_Tg5TY0_"(ptr swiftasync initializes((152, 160)) %0) #7 {
  %2 = getelementptr inbounds nuw i8, ptr %0, i64 144
  %3 = load ptr, ptr %2, align 8
  %4 = getelementptr inbounds nuw i8, ptr %0, i64 136
  %5 = load ptr, ptr %4, align 8
  %6 = getelementptr inbounds nuw i8, ptr %0, i64 120
  %7 = load ptr, ptr %6, align 8
  %8 = getelementptr inbounds nuw i8, ptr %0, i64 112
  %9 = load ptr, ptr %8, align 8
  %10 = getelementptr inbounds nuw i8, ptr %0, i64 80
  %11 = getelementptr inbounds nuw i8, ptr %0, i64 72
  %12 = load i64, ptr %11, align 8
  %13 = getelementptr inbounds nuw i8, ptr %0, i64 64
  %14 = load i64, ptr %13, align 8
  tail call swiftcc void @"$ss15ContinuousClockV3nowAB7InstantVvgZ"(ptr noalias sret(%swift.opaque) %5)
  tail call swiftcc void @"$ss15ContinuousClockV7InstantV8advanced2byADs8DurationV_tF"(ptr noalias sret(%swift.opaque) %3, i64 %14, i64 %12, ptr noalias swiftself %5)
  %15 = getelementptr inbounds nuw i8, ptr %7, i64 8
  %16 = load ptr, ptr %15, align 8, !invariant.load !41
  %17 = getelementptr inbounds nuw i8, ptr %0, i64 152
  store ptr %16, ptr %17, align 8
  tail call void %16(ptr noalias %5, ptr %9) #5
  tail call swiftcc void @"$ss15ContinuousClockV3nowAB7InstantVvgZ"(ptr noalias sret(%swift.opaque) %5)
  %18 = tail call swiftcc i1 @"$ss15ContinuousClockV7InstantV1loiySbAD_ADtFZ"(ptr noalias %5, ptr noalias %3)
  tail call void %16(ptr noalias %5, ptr %9) #5
  %19 = load ptr, ptr %10, align 8
  %20 = getelementptr inbounds nuw i8, ptr %0, i64 56
  %21 = load i64, ptr %20, align 8
  %22 = getelementptr inbounds nuw i8, ptr %19, i64 16
  %23 = load ptr, ptr %22, align 8
  %24 = getelementptr inbounds nuw i8, ptr %23, i64 16
  %25 = getelementptr inbounds nuw i8, ptr %23, i64 24
  tail call void @os_unfair_lock_lock(ptr nonnull %25)
  %26 = load ptr, ptr %24, align 8
  %27 = tail call ptr @swift_bridgeObjectRetain(ptr returned %26) #5
  tail call void @os_unfair_lock_unlock(ptr nonnull %25)
  %28 = getelementptr inbounds nuw i8, ptr %26, i64 16
  %29 = load i64, ptr %28, align 8, !range !43
  tail call void @swift_bridgeObjectRelease(ptr %26) #5
  br i1 %18, label %30, label %32

30:                                               ; preds = %1
  %31 = icmp slt i64 %29, %21
  br i1 %31, label %34, label %58

32:                                               ; preds = %1
  %33 = icmp sge i64 %29, %21
  br label %58

34:                                               ; preds = %30
  %35 = getelementptr inbounds nuw i8, ptr %0, i64 16
  %36 = getelementptr inbounds nuw i8, ptr %0, i64 40
  %37 = load ptr, ptr %17, align 8
  %38 = load ptr, ptr %4, align 8
  %39 = getelementptr inbounds nuw i8, ptr %0, i64 128
  %40 = load ptr, ptr %39, align 8
  %41 = load ptr, ptr %8, align 8
  %42 = getelementptr inbounds nuw i8, ptr %0, i64 104
  %43 = load ptr, ptr %42, align 8
  %44 = getelementptr inbounds nuw i8, ptr %0, i64 88
  %45 = load ptr, ptr %44, align 8
  %46 = getelementptr inbounds nuw i8, ptr %0, i64 32
  %47 = getelementptr inbounds nuw i8, ptr %0, i64 48
  tail call swiftcc void @"$ss5ClockPss010ContinuousA0VRszrlE10continuousADvgZ"(ptr noalias sret(%swift.opaque) %43)
  tail call void @llvm.lifetime.start.p0(i64 16, ptr nonnull %36)
  store i64 5000000000000000, ptr %36, align 8
  store i64 0, ptr %47, align 8
  tail call void @llvm.lifetime.start.p0(i64 17, ptr nonnull %35)
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(16) %35, i8 0, i64 16, i1 false)
  store i8 1, ptr %46, align 8
  %48 = tail call ptr @"$ss15ContinuousClockVABs0B0sWl"() #40
  tail call swiftcc void @"$ss5ClockP3now7InstantQzvgTj"(ptr noalias sret(%swift.opaque) %38, ptr noalias swiftself %43, ptr %45, ptr %48)
  %49 = tail call ptr @"$ss15ContinuousClockV7InstantVADs0C8ProtocolsWl"() #40
  tail call swiftcc void @"$ss15InstantProtocolP8advanced2byx8DurationQz_tFTj"(ptr noalias sret(%swift.opaque) %40, ptr noalias nonnull %36, ptr noalias swiftself %38, ptr %41, ptr %49)
  tail call void %37(ptr noalias %38, ptr %41) #5
  %50 = load i32, ptr getelementptr inbounds nuw (i8, ptr @"$ss5ClockP5sleep5until9tolerancey7InstantQz_8DurationQzSgtYaKFTjTu", i64 4), align 4
  %51 = zext i32 %50 to i64
  %52 = tail call swiftcc ptr @swift_task_alloc(i64 %51) #12
  %53 = getelementptr inbounds nuw i8, ptr %0, i64 160
  store ptr %52, ptr %53, align 8
  tail call void @llvm.lifetime.start.p0(i64 -1, ptr %52)
  store ptr %0, ptr %52, align 8
  %54 = getelementptr inbounds nuw i8, ptr %52, i64 8
  store ptr @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLC17waitForEventCount_6withinSbSi_s8DurationVtYaFAA6WindowV_Tg5TQ1_", ptr %54, align 8
  %55 = load ptr, ptr %39, align 8
  %56 = load ptr, ptr %42, align 8
  %57 = load ptr, ptr %44, align 8
  musttail call swifttailcc void @"$ss5ClockP5sleep5until9tolerancey7InstantQz_8DurationQzSgtYaKFTj"(ptr nonnull swiftasync %52, ptr noalias %55, ptr noalias nonnull %35, ptr noalias swiftself %56, ptr %57, ptr %48) #5
  ret void

58:                                               ; preds = %30, %32
  %59 = phi i1 [ %33, %32 ], [ true, %30 ]
  %60 = load ptr, ptr %17, align 8
  %61 = load ptr, ptr %2, align 8
  %62 = load ptr, ptr %4, align 8
  %63 = getelementptr inbounds nuw i8, ptr %0, i64 128
  %64 = load ptr, ptr %63, align 8
  %65 = load ptr, ptr %8, align 8
  %66 = getelementptr inbounds nuw i8, ptr %0, i64 104
  %67 = load ptr, ptr %66, align 8
  tail call void %60(ptr noalias %61, ptr %65) #5
  tail call void @llvm.lifetime.end.p0(i64 -1, ptr %61)
  tail call swiftcc void @swift_task_dealloc(ptr %61) #12
  tail call void @llvm.lifetime.end.p0(i64 -1, ptr %62)
  tail call swiftcc void @swift_task_dealloc(ptr %62) #12
  tail call void @llvm.lifetime.end.p0(i64 -1, ptr %64)
  tail call swiftcc void @swift_task_dealloc(ptr %64) #12
  tail call void @llvm.lifetime.end.p0(i64 -1, ptr %67)
  tail call swiftcc void @swift_task_dealloc(ptr %67) #12
  %68 = getelementptr inbounds nuw i8, ptr %0, i64 8
  %69 = load ptr, ptr %68, align 8
  musttail call swifttailcc void %69(ptr nonnull swiftasync %0, i1 %59) #5
  ret void
}

; Function Attrs: noinline
define internal swifttailcc void @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLC17waitForEventCount_6withinSbSi_s8DurationVtYaFAA6WindowV_Tg5TQ1_"(ptr readonly swiftasync captures(none) %0, ptr swiftself %1) #8 {
  %3 = load ptr, ptr %0, align 8
  %4 = tail call ptr @llvm.swift.async.context.addr()
  store ptr %3, ptr %4, align 8
  %5 = getelementptr inbounds nuw i8, ptr %3, i64 160
  %6 = load ptr, ptr %5, align 8
  %7 = getelementptr inbounds nuw i8, ptr %3, i64 152
  %8 = load ptr, ptr %7, align 8
  %9 = getelementptr inbounds nuw i8, ptr %3, i64 128
  %10 = load ptr, ptr %9, align 8
  %11 = getelementptr inbounds nuw i8, ptr %3, i64 112
  %12 = load ptr, ptr %11, align 8
  %13 = load ptr, ptr %0, align 8
  %14 = getelementptr inbounds nuw i8, ptr %3, i64 168
  store ptr %1, ptr %14, align 8
  tail call swiftcc void @swift_task_dealloc(ptr nonnull %6) #12
  tail call void @llvm.lifetime.end.p0(i64 -1, ptr nonnull %6)
  %15 = icmp eq ptr %1, null
  tail call void %8(ptr noalias %10, ptr %12) #5
  br i1 %15, label %16, label %27

16:                                               ; preds = %2
  %17 = getelementptr inbounds nuw i8, ptr %3, i64 16
  %18 = getelementptr inbounds nuw i8, ptr %3, i64 40
  %19 = getelementptr inbounds nuw i8, ptr %3, i64 104
  %20 = load ptr, ptr %19, align 8
  %21 = getelementptr inbounds nuw i8, ptr %3, i64 96
  %22 = load ptr, ptr %21, align 8
  %23 = getelementptr inbounds nuw i8, ptr %3, i64 88
  %24 = load ptr, ptr %23, align 8
  %25 = getelementptr inbounds nuw i8, ptr %22, i64 8
  %26 = load ptr, ptr %25, align 8, !invariant.load !41
  tail call void %26(ptr noalias %20, ptr %24) #5
  tail call void @llvm.lifetime.end.p0(i64 17, ptr nonnull %17)
  tail call void @llvm.lifetime.end.p0(i64 16, ptr nonnull %18)
  musttail call swifttailcc void @swift_task_switch(ptr swiftasync %13, ptr nonnull @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLC17waitForEventCount_6withinSbSi_s8DurationVtYaFAA6WindowV_Tg5TY2_", i64 0, i64 0) #5
  ret void

27:                                               ; preds = %2
  musttail call swifttailcc void @swift_task_switch(ptr swiftasync %13, ptr nonnull @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLC17waitForEventCount_6withinSbSi_s8DurationVtYaFAA6WindowV_Tg5TY3_", i64 0, i64 0) #5
  ret void
}

; Function Attrs: noinline
define internal swifttailcc void @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLC17waitForEventCount_6withinSbSi_s8DurationVtYaFAA6WindowV_Tg5TY2_"(ptr swiftasync %0) #7 {
  %2 = getelementptr inbounds nuw i8, ptr %0, i64 152
  %3 = load ptr, ptr %2, align 8
  %4 = getelementptr inbounds nuw i8, ptr %0, i64 144
  %5 = load ptr, ptr %4, align 8
  %6 = getelementptr inbounds nuw i8, ptr %0, i64 136
  %7 = load ptr, ptr %6, align 8
  %8 = getelementptr inbounds nuw i8, ptr %0, i64 112
  %9 = load ptr, ptr %8, align 8
  tail call swiftcc void @"$ss15ContinuousClockV3nowAB7InstantVvgZ"(ptr noalias sret(%swift.opaque) %7)
  %10 = tail call swiftcc i1 @"$ss15ContinuousClockV7InstantV1loiySbAD_ADtFZ"(ptr noalias %7, ptr noalias %5)
  tail call void %3(ptr noalias %7, ptr %9) #5
  %11 = getelementptr inbounds nuw i8, ptr %0, i64 80
  %12 = load ptr, ptr %11, align 8
  %13 = getelementptr inbounds nuw i8, ptr %0, i64 56
  %14 = load i64, ptr %13, align 8
  %15 = getelementptr inbounds nuw i8, ptr %12, i64 16
  %16 = load ptr, ptr %15, align 8
  %17 = getelementptr inbounds nuw i8, ptr %16, i64 16
  %18 = getelementptr inbounds nuw i8, ptr %16, i64 24
  tail call void @os_unfair_lock_lock(ptr nonnull %18)
  %19 = load ptr, ptr %17, align 8
  %20 = tail call ptr @swift_bridgeObjectRetain(ptr returned %19) #5
  tail call void @os_unfair_lock_unlock(ptr nonnull %18)
  %21 = getelementptr inbounds nuw i8, ptr %19, i64 16
  %22 = load i64, ptr %21, align 8, !range !43
  tail call void @swift_bridgeObjectRelease(ptr %19) #5
  br i1 %10, label %23, label %25

23:                                               ; preds = %1
  %24 = icmp slt i64 %22, %14
  br i1 %24, label %27, label %51

25:                                               ; preds = %1
  %26 = icmp sge i64 %22, %14
  br label %51

27:                                               ; preds = %23
  %28 = getelementptr inbounds nuw i8, ptr %0, i64 16
  %29 = getelementptr inbounds nuw i8, ptr %0, i64 40
  %30 = load ptr, ptr %2, align 8
  %31 = load ptr, ptr %6, align 8
  %32 = getelementptr inbounds nuw i8, ptr %0, i64 128
  %33 = load ptr, ptr %32, align 8
  %34 = load ptr, ptr %8, align 8
  %35 = getelementptr inbounds nuw i8, ptr %0, i64 104
  %36 = load ptr, ptr %35, align 8
  %37 = getelementptr inbounds nuw i8, ptr %0, i64 88
  %38 = load ptr, ptr %37, align 8
  %39 = getelementptr inbounds nuw i8, ptr %0, i64 32
  %40 = getelementptr inbounds nuw i8, ptr %0, i64 48
  tail call swiftcc void @"$ss5ClockPss010ContinuousA0VRszrlE10continuousADvgZ"(ptr noalias sret(%swift.opaque) %36)
  tail call void @llvm.lifetime.start.p0(i64 16, ptr nonnull %29)
  store i64 5000000000000000, ptr %29, align 8
  store i64 0, ptr %40, align 8
  tail call void @llvm.lifetime.start.p0(i64 17, ptr nonnull %28)
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(16) %28, i8 0, i64 16, i1 false)
  store i8 1, ptr %39, align 8
  %41 = tail call ptr @"$ss15ContinuousClockVABs0B0sWl"() #40
  tail call swiftcc void @"$ss5ClockP3now7InstantQzvgTj"(ptr noalias sret(%swift.opaque) %31, ptr noalias swiftself %36, ptr %38, ptr %41)
  %42 = tail call ptr @"$ss15ContinuousClockV7InstantVADs0C8ProtocolsWl"() #40
  tail call swiftcc void @"$ss15InstantProtocolP8advanced2byx8DurationQz_tFTj"(ptr noalias sret(%swift.opaque) %33, ptr noalias nonnull %29, ptr noalias swiftself %31, ptr %34, ptr %42)
  tail call void %30(ptr noalias %31, ptr %34) #5
  %43 = load i32, ptr getelementptr inbounds nuw (i8, ptr @"$ss5ClockP5sleep5until9tolerancey7InstantQz_8DurationQzSgtYaKFTjTu", i64 4), align 4
  %44 = zext i32 %43 to i64
  %45 = tail call swiftcc ptr @swift_task_alloc(i64 %44) #12
  %46 = getelementptr inbounds nuw i8, ptr %0, i64 160
  store ptr %45, ptr %46, align 8
  tail call void @llvm.lifetime.start.p0(i64 -1, ptr %45)
  store ptr %0, ptr %45, align 8
  %47 = getelementptr inbounds nuw i8, ptr %45, i64 8
  store ptr @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLC17waitForEventCount_6withinSbSi_s8DurationVtYaFAA6WindowV_Tg5TQ1_", ptr %47, align 8
  %48 = load ptr, ptr %32, align 8
  %49 = load ptr, ptr %35, align 8
  %50 = load ptr, ptr %37, align 8
  musttail call swifttailcc void @"$ss5ClockP5sleep5until9tolerancey7InstantQz_8DurationQzSgtYaKFTj"(ptr nonnull swiftasync %45, ptr noalias %48, ptr noalias nonnull %28, ptr noalias swiftself %49, ptr %50, ptr %41) #5
  ret void

51:                                               ; preds = %23, %25
  %52 = phi i1 [ %26, %25 ], [ true, %23 ]
  %53 = load ptr, ptr %2, align 8
  %54 = load ptr, ptr %4, align 8
  %55 = load ptr, ptr %6, align 8
  %56 = getelementptr inbounds nuw i8, ptr %0, i64 128
  %57 = load ptr, ptr %56, align 8
  %58 = load ptr, ptr %8, align 8
  %59 = getelementptr inbounds nuw i8, ptr %0, i64 104
  %60 = load ptr, ptr %59, align 8
  tail call void %53(ptr noalias %54, ptr %58) #5
  tail call void @llvm.lifetime.end.p0(i64 -1, ptr %54)
  tail call swiftcc void @swift_task_dealloc(ptr %54) #12
  tail call void @llvm.lifetime.end.p0(i64 -1, ptr %55)
  tail call swiftcc void @swift_task_dealloc(ptr %55) #12
  tail call void @llvm.lifetime.end.p0(i64 -1, ptr %57)
  tail call swiftcc void @swift_task_dealloc(ptr %57) #12
  tail call void @llvm.lifetime.end.p0(i64 -1, ptr %60)
  tail call swiftcc void @swift_task_dealloc(ptr %60) #12
  %61 = getelementptr inbounds nuw i8, ptr %0, i64 8
  %62 = load ptr, ptr %61, align 8
  musttail call swifttailcc void %62(ptr nonnull swiftasync %0, i1 %52) #5
  ret void
}

; Function Attrs: noinline
define internal swifttailcc void @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLC17waitForEventCount_6withinSbSi_s8DurationVtYaFAA6WindowV_Tg5TY3_"(ptr swiftasync %0) #7 {
  %2 = getelementptr inbounds nuw i8, ptr %0, i64 16
  %3 = getelementptr inbounds nuw i8, ptr %0, i64 40
  %4 = getelementptr inbounds nuw i8, ptr %0, i64 168
  %5 = load ptr, ptr %4, align 8
  %6 = getelementptr inbounds nuw i8, ptr %0, i64 104
  %7 = load ptr, ptr %6, align 8
  %8 = getelementptr inbounds nuw i8, ptr %0, i64 96
  %9 = load ptr, ptr %8, align 8
  %10 = getelementptr inbounds nuw i8, ptr %0, i64 88
  %11 = load ptr, ptr %10, align 8
  %12 = getelementptr inbounds nuw i8, ptr %9, i64 8
  tail call void @swift_errorRelease(ptr nonnull %5) #5
  tail call void @llvm.lifetime.end.p0(i64 17, ptr nonnull %2)
  tail call void @llvm.lifetime.end.p0(i64 16, ptr nonnull %3)
  %13 = load ptr, ptr %12, align 8, !invariant.load !41
  tail call void %13(ptr noalias %7, ptr %11) #5
  %14 = getelementptr inbounds nuw i8, ptr %0, i64 152
  %15 = load ptr, ptr %14, align 8
  %16 = getelementptr inbounds nuw i8, ptr %0, i64 144
  %17 = load ptr, ptr %16, align 8
  %18 = getelementptr inbounds nuw i8, ptr %0, i64 136
  %19 = load ptr, ptr %18, align 8
  %20 = getelementptr inbounds nuw i8, ptr %0, i64 112
  %21 = load ptr, ptr %20, align 8
  tail call swiftcc void @"$ss15ContinuousClockV3nowAB7InstantVvgZ"(ptr noalias sret(%swift.opaque) %19)
  %22 = tail call swiftcc i1 @"$ss15ContinuousClockV7InstantV1loiySbAD_ADtFZ"(ptr noalias %19, ptr noalias %17)
  tail call void %15(ptr noalias %19, ptr %21) #5
  %23 = getelementptr inbounds nuw i8, ptr %0, i64 80
  %24 = load ptr, ptr %23, align 8
  %25 = getelementptr inbounds nuw i8, ptr %0, i64 56
  %26 = load i64, ptr %25, align 8
  %27 = getelementptr inbounds nuw i8, ptr %24, i64 16
  %28 = load ptr, ptr %27, align 8
  %29 = getelementptr inbounds nuw i8, ptr %28, i64 16
  %30 = getelementptr inbounds nuw i8, ptr %28, i64 24
  tail call void @os_unfair_lock_lock(ptr nonnull %30)
  %31 = load ptr, ptr %29, align 8
  %32 = tail call ptr @swift_bridgeObjectRetain(ptr returned %31) #5
  tail call void @os_unfair_lock_unlock(ptr nonnull %30)
  %33 = getelementptr inbounds nuw i8, ptr %31, i64 16
  %34 = load i64, ptr %33, align 8, !range !43
  tail call void @swift_bridgeObjectRelease(ptr %31) #5
  br i1 %22, label %35, label %37

35:                                               ; preds = %1
  %36 = icmp slt i64 %34, %26
  br i1 %36, label %39, label %59

37:                                               ; preds = %1
  %38 = icmp sge i64 %34, %26
  br label %59

39:                                               ; preds = %35
  %40 = load ptr, ptr %14, align 8
  %41 = load ptr, ptr %18, align 8
  %42 = getelementptr inbounds nuw i8, ptr %0, i64 128
  %43 = load ptr, ptr %42, align 8
  %44 = load ptr, ptr %20, align 8
  %45 = load ptr, ptr %6, align 8
  %46 = load ptr, ptr %10, align 8
  %47 = getelementptr inbounds nuw i8, ptr %0, i64 32
  %48 = getelementptr inbounds nuw i8, ptr %0, i64 48
  tail call swiftcc void @"$ss5ClockPss010ContinuousA0VRszrlE10continuousADvgZ"(ptr noalias sret(%swift.opaque) %45)
  tail call void @llvm.lifetime.start.p0(i64 16, ptr nonnull %3)
  store i64 5000000000000000, ptr %3, align 8
  store i64 0, ptr %48, align 8
  tail call void @llvm.lifetime.start.p0(i64 17, ptr nonnull %2)
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(16) %2, i8 0, i64 16, i1 false)
  store i8 1, ptr %47, align 8
  %49 = tail call ptr @"$ss15ContinuousClockVABs0B0sWl"() #40
  tail call swiftcc void @"$ss5ClockP3now7InstantQzvgTj"(ptr noalias sret(%swift.opaque) %41, ptr noalias swiftself %45, ptr %46, ptr %49)
  %50 = tail call ptr @"$ss15ContinuousClockV7InstantVADs0C8ProtocolsWl"() #40
  tail call swiftcc void @"$ss15InstantProtocolP8advanced2byx8DurationQz_tFTj"(ptr noalias sret(%swift.opaque) %43, ptr noalias nonnull %3, ptr noalias swiftself %41, ptr %44, ptr %50)
  tail call void %40(ptr noalias %41, ptr %44) #5
  %51 = load i32, ptr getelementptr inbounds nuw (i8, ptr @"$ss5ClockP5sleep5until9tolerancey7InstantQz_8DurationQzSgtYaKFTjTu", i64 4), align 4
  %52 = zext i32 %51 to i64
  %53 = tail call swiftcc ptr @swift_task_alloc(i64 %52) #12
  %54 = getelementptr inbounds nuw i8, ptr %0, i64 160
  store ptr %53, ptr %54, align 8
  tail call void @llvm.lifetime.start.p0(i64 -1, ptr %53)
  store ptr %0, ptr %53, align 8
  %55 = getelementptr inbounds nuw i8, ptr %53, i64 8
  store ptr @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLC17waitForEventCount_6withinSbSi_s8DurationVtYaFAA6WindowV_Tg5TQ1_", ptr %55, align 8
  %56 = load ptr, ptr %42, align 8
  %57 = load ptr, ptr %6, align 8
  %58 = load ptr, ptr %10, align 8
  musttail call swifttailcc void @"$ss5ClockP5sleep5until9tolerancey7InstantQz_8DurationQzSgtYaKFTj"(ptr nonnull swiftasync %53, ptr noalias %56, ptr noalias nonnull %2, ptr noalias swiftself %57, ptr %58, ptr %49) #5
  ret void

59:                                               ; preds = %35, %37
  %60 = phi i1 [ %38, %37 ], [ true, %35 ]
  %61 = load ptr, ptr %14, align 8
  %62 = load ptr, ptr %16, align 8
  %63 = load ptr, ptr %18, align 8
  %64 = getelementptr inbounds nuw i8, ptr %0, i64 128
  %65 = load ptr, ptr %64, align 8
  %66 = load ptr, ptr %20, align 8
  %67 = load ptr, ptr %6, align 8
  tail call void %61(ptr noalias %62, ptr %66) #5
  tail call void @llvm.lifetime.end.p0(i64 -1, ptr %62)
  tail call swiftcc void @swift_task_dealloc(ptr %62) #12
  tail call void @llvm.lifetime.end.p0(i64 -1, ptr %63)
  tail call swiftcc void @swift_task_dealloc(ptr %63) #12
  tail call void @llvm.lifetime.end.p0(i64 -1, ptr %65)
  tail call swiftcc void @swift_task_dealloc(ptr %65) #12
  tail call void @llvm.lifetime.end.p0(i64 -1, ptr %67)
  tail call swiftcc void @swift_task_dealloc(ptr %67) #12
  %68 = getelementptr inbounds nuw i8, ptr %0, i64 8
  %69 = load ptr, ptr %68, align 8
  musttail call swifttailcc void %69(ptr nonnull swiftasync %0, i1 %60) #5
  ret void
}

define internal swiftcc void @"$s4null10ShapeTestsV5shapeyyYaKF7windowsL_2ofs10ArraySliceVyAA6WindowVGyyKXE_tYaKF7Testing12__ExpressionVSgyXEfu0_"(ptr noalias sret(%swift.opaque) %0) #1 {
  %2 = tail call swiftcc %swift.metadata_response @"$s7Testing12__ExpressionVMa"(i64 0) #40
  %3 = extractvalue %swift.metadata_response %2, 0
  %4 = getelementptr inbounds i8, ptr %3, i64 -8
  %5 = load ptr, ptr %4, align 8, !invariant.load !41, !dereferenceable !42
  %6 = getelementptr inbounds nuw i8, ptr %5, i64 56
  %7 = load ptr, ptr %6, align 8, !invariant.load !41
  tail call void %7(ptr noalias %0, i32 1, i32 1, ptr %3) #5
  ret void
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(none)
define internal swiftcc { i64, i64 } @"$s4null10ShapeTestsV5shapeyyYaKF7windowsL_2ofs10ArraySliceVyAA6WindowVGyyKXE_tYaKFSSSgyXEfu1_"() #0 {
  ret { i64, i64 } zeroinitializer
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(none)
define internal swiftcc { i64, i64 } @"$s4null10ShapeTestsV5shapeyyYaKF7windowsL_2ofs10ArraySliceVyAA6WindowVGyyKXE_tYaKFSSSgyXEfu2_"() #0 {
  ret { i64, i64 } zeroinitializer
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(none)
define internal swiftcc { i64, i64 } @"$s4null10ShapeTestsV5shapeyyYaKF7windowsL_2ofs10ArraySliceVyAA6WindowVGyyKXE_tYaKFSSSgyXEfu3_"() #0 {
  ret { i64, i64 } zeroinitializer
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(none)
define internal swiftcc noundef nonnull ptr @"$s4null10ShapeTestsV5shapeyyYaKF7windowsL_2ofs10ArraySliceVyAA6WindowVGyyKXE_tYaKFSay7Testing7CommentVGyXEfu4_"() #0 {
  ret ptr @_swiftEmptyArrayStorage
}

define linkonce_odr hidden swiftcc { ptr, ptr, i64, i64 } @"$sSlsE9dropFirsty11SubSequenceQzSiFSay4null6WindowVG_Tg5"(i64 %0, ptr %1) local_unnamed_addr #1 {
  %3 = icmp slt i64 %0, 0
  br i1 %3, label %17, label %4, !prof !44

4:                                                ; preds = %2
  %5 = icmp eq i64 %0, 0
  %6 = getelementptr inbounds nuw i8, ptr %1, i64 16
  %7 = load i64, ptr %6, align 8, !range !43
  %8 = tail call i64 @llvm.umin.i64(i64 %7, i64 %0)
  %9 = select i1 %5, i64 0, i64 %8
  %10 = getelementptr inbounds nuw i8, ptr %1, i64 32
  %11 = shl nuw i64 %7, 1
  %12 = or disjoint i64 %11, 1
  %13 = insertvalue { ptr, ptr, i64, i64 } undef, ptr %1, 0
  %14 = insertvalue { ptr, ptr, i64, i64 } %13, ptr %10, 1
  %15 = insertvalue { ptr, ptr, i64, i64 } %14, i64 %9, 2
  %16 = insertvalue { ptr, ptr, i64, i64 } %15, i64 %12, 3
  ret { ptr, ptr, i64, i64 } %16

17:                                               ; preds = %2
  tail call void @llvm.trap() #43
  unreachable
}

define internal swiftcc void @"$s4null10ShapeTestsV5shapeyyYaKFyyXEfU_"(ptr noalias %0, ptr readnone swiftself captures(none) %1, ptr noalias nonnull readnone swifterror captures(none) dereferenceable(8) %2) unnamed_addr #1 {
  %4 = alloca %T4null6WindowV, align 8
  %5 = tail call ptr @__swift_instantiateConcreteTypeFromMangledNameV2(ptr nonnull @"$sScS12ContinuationV11YieldResultOy4null6WindowV__GMd", ptr nonnull @"$sScS12ContinuationV11YieldResultOy4null6WindowV__GMR") #41
  %6 = getelementptr inbounds i8, ptr %5, i64 -8
  %7 = load ptr, ptr %6, align 8, !invariant.load !41, !dereferenceable !42
  %8 = getelementptr inbounds nuw i8, ptr %7, i64 64
  %9 = load i64, ptr %8, align 8, !invariant.load !41
  %10 = alloca i8, i64 %9, align 16
  call void @llvm.lifetime.start.p0(i64 -1, ptr nonnull %10)
  call void @llvm.lifetime.start.p0(i64 8, ptr nonnull %4)
  store i64 1, ptr %4, align 8
  %11 = tail call ptr @__swift_instantiateConcreteTypeFromMangledNameV2(ptr nonnull @"$sScS12ContinuationVy4null6WindowV_GMd", ptr nonnull @"$sScS12ContinuationVy4null6WindowV_GMR") #41
  call swiftcc void @"$sScS12ContinuationV5yieldyAB11YieldResultOyx__GxnF"(ptr noalias nonnull sret(%swift.opaque) %10, ptr noalias nonnull %4, ptr %11, ptr noalias swiftself %0)
  %12 = getelementptr inbounds nuw i8, ptr %7, i64 8
  %13 = load ptr, ptr %12, align 8, !invariant.load !41
  call void %13(ptr noalias nonnull %10, ptr %5) #5
  call void @llvm.lifetime.end.p0(i64 8, ptr nonnull %4)
  call void @llvm.lifetime.end.p0(i64 -1, ptr nonnull %10)
  ret void
}

define internal swiftcc void @"$s4null10ShapeTestsV5shapeyyYaKF7Testing12__ExpressionVSgyXEfu2_"(ptr noalias sret(%swift.opaque) %0) #1 {
  %2 = tail call swiftcc %swift.metadata_response @"$s7Testing12__ExpressionVMa"(i64 0) #40
  %3 = extractvalue %swift.metadata_response %2, 0
  %4 = getelementptr inbounds i8, ptr %3, i64 -8
  %5 = load ptr, ptr %4, align 8, !invariant.load !41, !dereferenceable !42
  %6 = getelementptr inbounds nuw i8, ptr %5, i64 56
  %7 = load ptr, ptr %6, align 8, !invariant.load !41
  tail call void %7(ptr noalias %0, i32 1, i32 1, ptr %3) #5
  ret void
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(none)
define internal swiftcc { i64, i64 } @"$s4null10ShapeTestsV5shapeyyYaKFSSSgyXEfu3_"() #0 {
  ret { i64, i64 } zeroinitializer
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(none)
define internal swiftcc { i64, i64 } @"$s4null10ShapeTestsV5shapeyyYaKFSSSgyXEfu4_"() #0 {
  ret { i64, i64 } zeroinitializer
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(none)
define internal swiftcc { i64, i64 } @"$s4null10ShapeTestsV5shapeyyYaKFSSSgyXEfu5_"() #0 {
  ret { i64, i64 } zeroinitializer
}

define internal swiftcc ptr @"$s4null10ShapeTestsV5shapeyyYaKFSay7Testing7CommentVGyXEfu6_"(ptr %0, ptr %1, i64 %2, i64 %3) unnamed_addr #1 {
  %5 = alloca [32 x i8], align 8
  %6 = alloca %Ts10ArraySliceVy4null6WindowVGSg, align 8
  %7 = alloca [32 x i8], align 8
  %8 = alloca [32 x i8], align 8
  %9 = tail call swiftcc %swift.metadata_response @"$s7Testing7CommentV19StringInterpolationVMa"(i64 0) #40
  %10 = extractvalue %swift.metadata_response %9, 0
  %11 = getelementptr inbounds i8, ptr %10, i64 -8
  %12 = load ptr, ptr %11, align 8, !invariant.load !41, !dereferenceable !42
  %13 = getelementptr inbounds nuw i8, ptr %12, i64 64
  %14 = load i64, ptr %13, align 8, !invariant.load !41
  %15 = alloca i8, i64 %14, align 16
  call void @llvm.lifetime.start.p0(i64 -1, ptr nonnull %15)
  %16 = tail call ptr @__swift_instantiateConcreteTypeFromMangledNameV2(ptr nonnull @"$ss23_ContiguousArrayStorageCy7Testing7CommentVGMd", ptr nonnull @"$ss23_ContiguousArrayStorageCy7Testing7CommentVGMR") #41
  %17 = tail call swiftcc %swift.metadata_response @"$s7Testing7CommentVMa"(i64 0) #40
  %18 = extractvalue %swift.metadata_response %17, 0
  %19 = getelementptr inbounds i8, ptr %18, i64 -8
  %20 = load ptr, ptr %19, align 8, !invariant.load !41, !dereferenceable !42
  %21 = getelementptr inbounds nuw i8, ptr %20, i64 72
  %22 = load i64, ptr %21, align 8, !invariant.load !41
  %23 = getelementptr inbounds nuw i8, ptr %20, i64 80
  %24 = load i32, ptr %23, align 8, !invariant.load !41
  %25 = and i32 %24, 255
  %26 = zext nneg i32 %25 to i64
  %27 = add nuw nsw i64 %26, 32
  %28 = xor i64 %26, -1
  %29 = and i64 %27, %28
  %30 = add i64 %29, %22
  %31 = or i64 %26, 7
  %32 = tail call noalias ptr @swift_allocObject(ptr %16, i64 %30, i64 %31) #5
  %33 = getelementptr inbounds nuw i8, ptr %32, i64 16
  store i64 1, ptr %33, align 8
  %34 = getelementptr inbounds nuw i8, ptr %32, i64 24
  store i64 2, ptr %34, align 8
  %35 = getelementptr inbounds nuw i8, ptr %32, i64 %29
  call swiftcc void @"$s7Testing7CommentV19StringInterpolationV15literalCapacity18interpolationCountAESi_SitcfC"(ptr noalias nonnull sret(%swift.opaque) %15, i64 7, i64 1)
  call void @llvm.lifetime.start.p0(i64 32, ptr nonnull %5)
  %36 = call swiftcc { ptr, ptr } @"$s7Testing7CommentV19StringInterpolationV8rawValueSSvM"(ptr noalias nonnull dereferenceable(32) %5, ptr nonnull swiftself %15)
  %37 = extractvalue { ptr, ptr } %36, 0
  %38 = extractvalue { ptr, ptr } %36, 1
  call swiftcc void @"$sSS6appendyySSF"(i64 9071471082236262, ptr nonnull inttoptr (i64 -1801439850948198400 to ptr), ptr swiftself captures(none) dereferenceable(16) %38)
  call swiftcc void %37(ptr noalias nonnull dereferenceable(32) %5, i1 false)
  call void @llvm.lifetime.end.p0(i64 32, ptr nonnull %5)
  %39 = ptrtoint ptr %0 to i64
  %40 = ptrtoint ptr %1 to i64
  call void @llvm.lifetime.start.p0(i64 32, ptr nonnull %6)
  store i64 %39, ptr %6, align 8
  %41 = getelementptr inbounds nuw i8, ptr %6, i64 8
  store i64 %40, ptr %41, align 8
  %42 = getelementptr inbounds nuw i8, ptr %6, i64 16
  store i64 %2, ptr %42, align 8
  %43 = getelementptr inbounds nuw i8, ptr %6, i64 24
  store i64 %3, ptr %43, align 8
  %44 = call ptr @swift_unknownObjectRetain(ptr returned %0) #5
  %45 = call ptr @__swift_instantiateConcreteTypeFromMangledNameV2(ptr nonnull @"$ss10ArraySliceVy4null6WindowVGSgMd", ptr nonnull @"$ss10ArraySliceVy4null6WindowVGSgMR") #41
  %46 = call swiftcc { i64, ptr } @"$sSS7TestingE17describingForTestSSx_tclufC"(ptr noalias nonnull %6, ptr %45)
  %47 = extractvalue { i64, ptr } %46, 0
  %48 = extractvalue { i64, ptr } %46, 1
  call void @llvm.lifetime.end.p0(i64 32, ptr nonnull %6)
  call void @llvm.lifetime.start.p0(i64 32, ptr nonnull %7)
  %49 = call swiftcc { ptr, ptr } @"$s7Testing7CommentV19StringInterpolationV8rawValueSSvM"(ptr noalias nonnull dereferenceable(32) %7, ptr nonnull swiftself %15)
  %50 = extractvalue { ptr, ptr } %49, 0
  %51 = extractvalue { ptr, ptr } %49, 1
  call swiftcc void @"$sSS6appendyySSF"(i64 %47, ptr %48, ptr swiftself captures(none) dereferenceable(16) %51)
  call swiftcc void %50(ptr noalias nonnull dereferenceable(32) %7, i1 false)
  call void @llvm.lifetime.end.p0(i64 32, ptr nonnull %7)
  call void @swift_bridgeObjectRelease(ptr %48) #5
  call void @llvm.lifetime.start.p0(i64 32, ptr nonnull %8)
  %52 = call swiftcc { ptr, ptr } @"$s7Testing7CommentV19StringInterpolationV8rawValueSSvM"(ptr noalias nonnull dereferenceable(32) %8, ptr nonnull swiftself %15)
  %53 = extractvalue { ptr, ptr } %52, 0
  call swiftcc void %53(ptr noalias nonnull dereferenceable(32) %8, i1 false)
  call void @llvm.lifetime.end.p0(i64 32, ptr nonnull %8)
  call swiftcc void @"$s7Testing7CommentV19stringInterpolationA2C06StringD0V_tcfC"(ptr noalias sret(%swift.opaque) %35, ptr noalias nonnull %15)
  call void @llvm.lifetime.end.p0(i64 -1, ptr nonnull %15)
  ret ptr %32
}

define internal swiftcc ptr @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLC6streamADyxGScSyxG_tcfcAA6WindowV_Tg5"(ptr noalias %0, ptr returned swiftself captures(ret: address, provenance) initializes((16, 32)) %1) unnamed_addr #1 {
  %3 = alloca %swift.serial_executor_task_option, align 8
  %4 = tail call ptr @__swift_instantiateConcreteTypeFromMangledNameV2(ptr nonnull @"$sScSy4null6WindowVGMd", ptr nonnull @"$sScSy4null6WindowVGMR") #41
  %5 = getelementptr inbounds i8, ptr %4, i64 -8
  %6 = load ptr, ptr %5, align 8, !invariant.load !41, !dereferenceable !42
  %7 = getelementptr inbounds nuw i8, ptr %6, i64 64
  %8 = load i64, ptr %7, align 8, !invariant.load !41
  %9 = alloca i8, i64 %8, align 16
  call void @llvm.lifetime.start.p0(i64 -1, ptr nonnull %9)
  %10 = tail call ptr @__swift_instantiateConcreteTypeFromMangledNameV2(ptr nonnull @"$sScPSgMd", ptr nonnull @"$sScPSgMR") #41
  %11 = getelementptr inbounds i8, ptr %10, i64 -8
  %12 = load ptr, ptr %11, align 8, !invariant.load !41, !dereferenceable !42
  %13 = getelementptr inbounds nuw i8, ptr %12, i64 64
  %14 = load i64, ptr %13, align 8, !invariant.load !41
  %15 = alloca i8, i64 %14, align 16
  call void @llvm.lifetime.start.p0(i64 -1, ptr nonnull %15)
  %16 = getelementptr inbounds nuw i8, ptr %1, i64 16
  %17 = tail call ptr @__swift_instantiateConcreteTypeFromMangledNameV2(ptr nonnull @"$ss13ManagedBufferCySay4null6WindowVGSo16os_unfair_lock_sVGMd", ptr nonnull @"$ss13ManagedBufferCySay4null6WindowVGSo16os_unfair_lock_sVGMR") #41
  %18 = tail call noalias ptr @swift_allocObject(ptr %17, i64 28, i64 7) #5
  %19 = getelementptr inbounds nuw i8, ptr %18, i64 24
  store i32 0, ptr %19, align 8
  %20 = getelementptr inbounds nuw i8, ptr %18, i64 16
  store ptr @_swiftEmptyArrayStorage, ptr %20, align 8
  store ptr %18, ptr %16, align 8
  %21 = tail call ptr @__swift_instantiateConcreteTypeFromMangledNameV2(ptr nonnull @"$ss13ManagedBufferCyScTyyts5NeverOGSgSo16os_unfair_lock_sVGMd", ptr nonnull @"$ss13ManagedBufferCyScTyyts5NeverOGSgSo16os_unfair_lock_sVGMR") #41
  %22 = tail call noalias ptr @swift_allocObject(ptr %21, i64 28, i64 7) #5
  %23 = getelementptr inbounds nuw i8, ptr %22, i64 24
  store i32 0, ptr %23, align 8
  %24 = getelementptr inbounds nuw i8, ptr %22, i64 16
  store i64 0, ptr %24, align 8
  %25 = getelementptr inbounds nuw i8, ptr %1, i64 24
  store ptr %22, ptr %25, align 8
  %26 = tail call swiftcc %swift.metadata_response @"$sScPMa"(i64 0) #40
  %27 = extractvalue %swift.metadata_response %26, 0
  %28 = getelementptr inbounds i8, ptr %27, i64 -8
  %29 = load ptr, ptr %28, align 8, !invariant.load !41, !dereferenceable !42
  %30 = getelementptr inbounds nuw i8, ptr %29, i64 56
  %31 = load ptr, ptr %30, align 8, !invariant.load !41
  call void %31(ptr noalias nonnull %15, i32 1, i32 1, ptr %27) #5
  %32 = getelementptr inbounds nuw i8, ptr %6, i64 16
  %33 = load ptr, ptr %32, align 8, !invariant.load !41
  %34 = call ptr %33(ptr noalias nonnull %9, ptr noalias %0, ptr %4) #5
  %35 = getelementptr inbounds nuw i8, ptr %6, i64 80
  %36 = load i32, ptr %35, align 8, !invariant.load !41
  %37 = and i32 %36, 255
  %38 = zext nneg i32 %37 to i64
  %39 = xor i64 %38, -1
  %40 = add nuw nsw i64 %38, 32
  %41 = and i64 %40, %39
  %42 = or i64 %38, 7
  %43 = add i64 %8, 7
  %44 = add i64 %43, %41
  %45 = and i64 %44, -8
  %46 = add i64 %45, 8
  %47 = call noalias ptr @swift_allocObject(ptr nonnull getelementptr inbounds nuw (i8, ptr @metadata, i64 16), i64 %46, i64 %42) #5
  %48 = getelementptr inbounds nuw i8, ptr %47, i64 16
  %49 = getelementptr inbounds nuw i8, ptr %47, i64 24
  %50 = getelementptr inbounds nuw i8, ptr %47, i64 %41
  %51 = getelementptr inbounds nuw i8, ptr %6, i64 32
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(16) %48, i8 0, i64 16, i1 false)
  %52 = load ptr, ptr %51, align 8, !invariant.load !41
  %53 = call ptr %52(ptr noalias %50, ptr noalias nonnull %9, ptr %4) #5
  %54 = getelementptr inbounds i8, ptr %47, i64 %45
  store ptr %18, ptr %54, align 8
  %55 = getelementptr inbounds nuw i8, ptr %29, i64 48
  %56 = load ptr, ptr %55, align 8, !invariant.load !41
  %57 = call i32 %56(ptr noalias nonnull %15, i32 1, ptr %27) #41
  %58 = icmp eq i32 %57, 1
  %59 = call ptr @swift_retain(ptr nonnull returned %18) #44
  %60 = call ptr @swift_retain(ptr nonnull returned %18) #44
  br i1 %58, label %65, label %61

61:                                               ; preds = %2
  %62 = call swiftcc i8 @"$sScP8rawValues5UInt8Vvg"(ptr noalias nonnull swiftself %15)
  %63 = zext i8 %62 to i64
  %64 = or disjoint i64 %63, 7168
  br label %65

65:                                               ; preds = %2, %61
  %66 = phi i64 [ %64, %61 ], [ 7168, %2 ]
  %67 = load i64, ptr %48, align 8
  %68 = icmp eq i64 %67, 0
  br i1 %68, label %78, label %69

69:                                               ; preds = %65
  %70 = load i64, ptr %49, align 8
  %71 = inttoptr i64 %67 to ptr
  %72 = inttoptr i64 %70 to ptr
  %73 = call ptr @swift_getObjectType(ptr nonnull %71) #45
  %74 = call ptr @swift_unknownObjectRetain(ptr nonnull returned %71) #5
  %75 = call swiftcc { i64, i64 } @"$sScA15unownedExecutorScevgTj"(ptr nonnull swiftself %71, ptr %73, ptr %72)
  call void @swift_unknownObjectRelease(ptr nonnull %71) #5
  %76 = extractvalue { i64, i64 } %75, 0
  %77 = extractvalue { i64, i64 } %75, 1
  br label %78

78:                                               ; preds = %65, %69
  %79 = phi i64 [ %76, %69 ], [ 0, %65 ]
  %80 = phi i64 [ %77, %69 ], [ 0, %65 ]
  %81 = call noalias ptr @swift_allocObject(ptr nonnull getelementptr inbounds nuw (i8, ptr @metadata.11, i64 16), i64 32, i64 7) #5
  %82 = getelementptr inbounds nuw i8, ptr %81, i64 16
  store ptr @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLC6streamADyxGScSyxG_tcfcyyYacfU_AA6WindowV_Tg5TATu", ptr %82, align 8
  %83 = getelementptr inbounds nuw i8, ptr %81, i64 24
  store ptr %47, ptr %83, align 8
  %84 = or i64 %80, %79
  %85 = icmp eq i64 %84, 0
  br i1 %85, label %89, label %86

86:                                               ; preds = %78
  %87 = getelementptr inbounds nuw i8, ptr %3, i64 16
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(16) %3, i8 0, i64 16, i1 false)
  store i64 %79, ptr %87, align 8
  %88 = getelementptr inbounds nuw i8, ptr %3, i64 24
  store i64 %80, ptr %88, align 8
  br label %89

89:                                               ; preds = %86, %78
  %90 = phi ptr [ null, %78 ], [ %3, %86 ]
  %91 = call swiftcc %swift.async_task_and_context @swift_task_create(i64 %66, ptr %90, ptr nonnull getelementptr inbounds nuw (i8, ptr @"$sytN", i64 8), ptr nonnull @"$sxIeAgHr_xs5Error_pIegHrzo_s8SendableRzs5NeverORs_r0_lTRyt_Tg5TATu", ptr nonnull %81) #41
  %92 = extractvalue %swift.async_task_and_context %91, 0
  %93 = call ptr @"$sScPSgWOh"(ptr nonnull %15)
  %94 = load ptr, ptr %25, align 8
  %95 = getelementptr inbounds nuw i8, ptr %94, i64 16
  %96 = getelementptr inbounds nuw i8, ptr %94, i64 24
  call void @os_unfair_lock_lock(ptr nonnull %96)
  %97 = load i64, ptr %95, align 8
  %98 = inttoptr i64 %97 to ptr
  %99 = call ptr @swift_retain(ptr returned %92) #44
  call void @swift_release(ptr %98) #5
  %100 = ptrtoint ptr %92 to i64
  store i64 %100, ptr %95, align 8
  call void @os_unfair_lock_unlock(ptr nonnull %96)
  call void @swift_release(ptr nonnull %18) #5
  call void @swift_release(ptr %92) #5
  %101 = getelementptr inbounds nuw i8, ptr %6, i64 8
  %102 = load ptr, ptr %101, align 8, !invariant.load !41
  call void %102(ptr noalias %0, ptr nonnull %4) #5
  call void @llvm.lifetime.end.p0(i64 -1, ptr nonnull %15)
  call void @llvm.lifetime.end.p0(i64 -1, ptr nonnull %9)
  ret ptr %1
}

; Function Attrs: noinline nounwind
define internal swifttailcc void @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLC6streamADyxGScSyxG_tcfcyyYacfU_AA6WindowV_Tg5"(ptr noalias readnone captures(none) %0, ptr swiftasync initializes((40, 80)) %1, i64 %2, i64 %3, ptr noalias %4, ptr %5) #6 {
  %7 = tail call token @llvm.coro.id.async(i32 16, i32 16, i32 1, ptr nonnull @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLC6streamADyxGScSyxG_tcfcyyYacfU_AA6WindowV_Tg5Tu")
  %8 = tail call noalias nonnull ptr @llvm.coro.begin(token %7, ptr null)
  %9 = getelementptr inbounds nuw i8, ptr %1, i64 48
  store ptr %5, ptr %9, align 8
  %10 = getelementptr inbounds nuw i8, ptr %1, i64 40
  store ptr %4, ptr %10, align 8
  %11 = tail call ptr @__swift_instantiateConcreteTypeFromMangledNameV2(ptr nonnull @"$sScS8IteratorVy4null6WindowV_GMd", ptr nonnull @"$sScS8IteratorVy4null6WindowV_GMR") #41
  %12 = getelementptr inbounds nuw i8, ptr %1, i64 56
  store ptr %11, ptr %12, align 8
  %13 = getelementptr inbounds i8, ptr %11, i64 -8
  %14 = load ptr, ptr %13, align 8, !invariant.load !41, !dereferenceable !42
  %15 = getelementptr inbounds nuw i8, ptr %1, i64 64
  store ptr %14, ptr %15, align 8
  %16 = getelementptr inbounds nuw i8, ptr %14, i64 64
  %17 = load i64, ptr %16, align 8, !invariant.load !41
  %18 = add i64 %17, 15
  %19 = and i64 %18, -16
  %20 = tail call swiftcc ptr @swift_task_alloc(i64 %19) #12
  %21 = getelementptr inbounds nuw i8, ptr %1, i64 72
  store ptr %20, ptr %21, align 8
  tail call void @llvm.lifetime.start.p0(i64 -1, ptr %20)
  musttail call swifttailcc void @swift_task_switch(ptr swiftasync %1, ptr nonnull @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLC6streamADyxGScSyxG_tcfcyyYacfU_AA6WindowV_Tg5TY0_", i64 0, i64 0) #5
  ret void
}

; Function Attrs: noinline
define internal swifttailcc void @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLC6streamADyxGScSyxG_tcfcyyYacfU_AA6WindowV_Tg5TY0_"(ptr swiftasync initializes((80, 88)) %0) #7 {
  %2 = getelementptr inbounds nuw i8, ptr %0, i64 16
  %3 = getelementptr inbounds nuw i8, ptr %0, i64 72
  %4 = load ptr, ptr %3, align 8
  %5 = getelementptr inbounds nuw i8, ptr %0, i64 40
  %6 = load ptr, ptr %5, align 8
  %7 = tail call ptr @__swift_instantiateConcreteTypeFromMangledNameV2(ptr nonnull @"$sScSy4null6WindowVGMd", ptr nonnull @"$sScSy4null6WindowVGMR") #41
  tail call swiftcc void @"$sScS17makeAsyncIteratorScS0C0Vyx_GyF"(ptr noalias sret(%swift.opaque) %4, ptr %7, ptr noalias swiftself %6)
  %8 = getelementptr inbounds nuw i8, ptr %0, i64 80
  store ptr null, ptr %8, align 8
  tail call void @llvm.lifetime.start.p0(i64 9, ptr nonnull %2)
  %9 = load i32, ptr getelementptr inbounds nuw (i8, ptr @"$sScS8IteratorV4next9isolationxSgScA_pSgYi_tYaFTu", i64 4), align 4
  %10 = zext i32 %9 to i64
  %11 = tail call swiftcc ptr @swift_task_alloc(i64 %10) #12
  %12 = getelementptr inbounds nuw i8, ptr %0, i64 88
  store ptr %11, ptr %12, align 8
  tail call void @llvm.lifetime.start.p0(i64 -1, ptr %11)
  store ptr %0, ptr %11, align 8
  %13 = getelementptr inbounds nuw i8, ptr %11, i64 8
  store ptr @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLC6streamADyxGScSyxG_tcfcyyYacfU_AA6WindowV_Tg5TQ1_", ptr %13, align 8
  %14 = load ptr, ptr %3, align 8
  %15 = getelementptr inbounds nuw i8, ptr %0, i64 56
  %16 = load ptr, ptr %15, align 8
  musttail call swifttailcc void @"$sScS8IteratorV4next9isolationxSgScA_pSgYi_tYaF"(ptr noalias nonnull %2, ptr nonnull swiftasync %11, i64 0, i64 0, ptr %16, ptr swiftself %14) #5
  ret void
}

; Function Attrs: noinline nounwind
define internal swifttailcc void @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLC6streamADyxGScSyxG_tcfcyyYacfU_AA6WindowV_Tg5TQ1_"(ptr readonly swiftasync captures(none) %0) #9 {
  %2 = load ptr, ptr %0, align 8
  %3 = tail call ptr @llvm.swift.async.context.addr()
  store ptr %2, ptr %3, align 8
  %4 = getelementptr inbounds nuw i8, ptr %2, i64 88
  %5 = load ptr, ptr %4, align 8
  %6 = load ptr, ptr %0, align 8
  tail call swiftcc void @swift_task_dealloc(ptr nonnull %5) #12
  tail call void @llvm.lifetime.end.p0(i64 -1, ptr nonnull %5)
  musttail call swifttailcc void @swift_task_switch(ptr swiftasync %6, ptr nonnull @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLC6streamADyxGScSyxG_tcfcyyYacfU_AA6WindowV_Tg5TY2_", i64 0, i64 0) #5
  ret void
}

; Function Attrs: noinline
define internal swifttailcc void @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLC6streamADyxGScSyxG_tcfcyyYacfU_AA6WindowV_Tg5TY2_"(ptr swiftasync %0) #7 {
  %2 = alloca swifterror ptr, align 8
  %3 = getelementptr inbounds nuw i8, ptr %0, i64 16
  %4 = getelementptr inbounds nuw i8, ptr %0, i64 32
  %5 = getelementptr inbounds nuw i8, ptr %0, i64 24
  %6 = load i8, ptr %5, align 8
  %7 = icmp eq i8 %6, 1
  br i1 %7, label %29, label %8

8:                                                ; preds = %1
  %9 = getelementptr inbounds nuw i8, ptr %0, i64 80
  %10 = load ptr, ptr %9, align 8
  %11 = getelementptr inbounds nuw i8, ptr %0, i64 48
  %12 = load ptr, ptr %11, align 8
  %13 = getelementptr inbounds nuw i8, ptr %12, i64 24
  %14 = getelementptr inbounds nuw i8, ptr %12, i64 16
  %15 = load i64, ptr %3, align 8
  tail call void @llvm.lifetime.end.p0(i64 9, ptr nonnull %3)
  tail call void @llvm.lifetime.start.p0(i64 8, ptr nonnull %4)
  store i64 %15, ptr %4, align 8
  tail call void @os_unfair_lock_lock(ptr nonnull %13)
  store ptr %10, ptr %2, align 8
  call swiftcc void @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLC6streamADyxGScSyxG_tcfcyyYacfU_ySayxGzYbXEfU_AA6WindowV_TG5"(ptr noalias sret(%swift.opaque) captures(none) undef, ptr nonnull captures(none) dereferenceable(8) %14, ptr noalias nonnull captures(none) dereferenceable(8) %4, ptr swiftself undef, ptr noalias nonnull swifterror captures(none) dereferenceable(8) %2)
  %16 = load ptr, ptr %2, align 8
  %17 = icmp eq ptr %16, null
  tail call void @os_unfair_lock_unlock(ptr nonnull %13)
  br i1 %17, label %18, label %28

18:                                               ; preds = %8
  tail call void @llvm.lifetime.end.p0(i64 8, ptr nonnull %4)
  store ptr null, ptr %9, align 8
  tail call void @llvm.lifetime.start.p0(i64 9, ptr nonnull %3)
  %19 = load i32, ptr getelementptr inbounds nuw (i8, ptr @"$sScS8IteratorV4next9isolationxSgScA_pSgYi_tYaFTu", i64 4), align 4
  %20 = zext i32 %19 to i64
  %21 = tail call swiftcc ptr @swift_task_alloc(i64 %20) #12
  %22 = getelementptr inbounds nuw i8, ptr %0, i64 88
  store ptr %21, ptr %22, align 8
  tail call void @llvm.lifetime.start.p0(i64 -1, ptr %21)
  store ptr %0, ptr %21, align 8
  %23 = getelementptr inbounds nuw i8, ptr %21, i64 8
  store ptr @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLC6streamADyxGScSyxG_tcfcyyYacfU_AA6WindowV_Tg5TQ1_", ptr %23, align 8
  %24 = getelementptr inbounds nuw i8, ptr %0, i64 72
  %25 = load ptr, ptr %24, align 8
  %26 = getelementptr inbounds nuw i8, ptr %0, i64 56
  %27 = load ptr, ptr %26, align 8
  musttail call swifttailcc void @"$sScS8IteratorV4next9isolationxSgScA_pSgYi_tYaF"(ptr noalias nonnull %3, ptr nonnull swiftasync %21, i64 0, i64 0, ptr %27, ptr swiftself %25) #5
  ret void

28:                                               ; preds = %8
  ret void

29:                                               ; preds = %1
  %30 = getelementptr inbounds nuw i8, ptr %0, i64 72
  %31 = load ptr, ptr %30, align 8
  %32 = getelementptr inbounds nuw i8, ptr %0, i64 64
  %33 = load ptr, ptr %32, align 8
  %34 = getelementptr inbounds nuw i8, ptr %0, i64 56
  %35 = load ptr, ptr %34, align 8
  %36 = getelementptr inbounds nuw i8, ptr %33, i64 8
  %37 = load ptr, ptr %36, align 8, !invariant.load !41
  tail call void %37(ptr noalias %31, ptr %35) #5
  tail call void @llvm.lifetime.end.p0(i64 9, ptr nonnull %3)
  tail call void @llvm.lifetime.end.p0(i64 -1, ptr %31)
  tail call swiftcc void @swift_task_dealloc(ptr %31) #12
  %38 = getelementptr inbounds nuw i8, ptr %0, i64 8
  %39 = load ptr, ptr %38, align 8
  musttail call swifttailcc void %39(ptr nonnull swiftasync %0) #5
  ret void
}

define internal swiftcc ptr @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLCfd"(ptr swiftself %0) unnamed_addr #1 {
  %2 = getelementptr inbounds nuw i8, ptr %0, i64 16
  %3 = load ptr, ptr %2, align 8
  call void @swift_release(ptr %3) #5
  %4 = getelementptr inbounds nuw i8, ptr %0, i64 24
  %5 = load ptr, ptr %4, align 8
  call void @swift_release(ptr %5) #5
  ret ptr %0
}

define internal swiftcc void @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLCfD"(ptr swiftself %0) #1 {
  %2 = call swiftcc ptr @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLCfd"(ptr swiftself %0)
  call void @swift_deallocClassInstance(ptr %2, i64 32, i64 7) #5
  ret void
}

; Function Attrs: noinline
define linkonce_odr hidden swifttailcc void @"$sxIeAgHr_xs5Error_pIegHrzo_s8SendableRzs5NeverORs_r0_lTRyt_Tg5"(ptr noalias captures(none) %0, ptr swiftasync %1, ptr %2, ptr %3) #10 {
  %5 = getelementptr inbounds nuw i8, ptr %1, i64 16
  %6 = tail call token @llvm.coro.id.async(i32 16, i32 16, i32 1, ptr nonnull @"$sxIeAgHr_xs5Error_pIegHrzo_s8SendableRzs5NeverORs_r0_lTRyt_Tg5Tu")
  %7 = tail call noalias nonnull ptr @llvm.coro.begin(token %6, ptr null)
  %8 = load i32, ptr %2, align 8
  %9 = sext i32 %8 to i64
  %10 = ptrtoint ptr %2 to i64
  %11 = add i64 %9, %10
  %12 = inttoptr i64 %11 to ptr
  %13 = getelementptr inbounds nuw i8, ptr %2, i64 4
  %14 = load i32, ptr %13, align 4
  %15 = zext i32 %14 to i64
  %16 = tail call swiftcc ptr @swift_task_alloc(i64 %15) #12
  store ptr %16, ptr %5, align 8
  tail call void @llvm.lifetime.start.p0(i64 -1, ptr %16)
  store ptr %1, ptr %16, align 8
  %17 = getelementptr inbounds nuw i8, ptr %16, i64 8
  store ptr @"$sxIeAgHr_xs5Error_pIegHrzo_s8SendableRzs5NeverORs_r0_lTRyt_Tg5TQ0_", ptr %17, align 8
  musttail call swifttailcc void %12(ptr noalias captures(none) %0, ptr nonnull swiftasync %16, ptr swiftself %3) #5
  ret void
}

; Function Attrs: noinline
define internal swifttailcc void @"$sxIeAgHr_xs5Error_pIegHrzo_s8SendableRzs5NeverORs_r0_lTRyt_Tg5TQ0_"(ptr readonly swiftasync captures(none) %0) #8 {
  %2 = load ptr, ptr %0, align 8
  %3 = tail call ptr @llvm.swift.async.context.addr()
  store ptr %2, ptr %3, align 8
  %4 = getelementptr inbounds nuw i8, ptr %2, i64 16
  %5 = load ptr, ptr %4, align 8
  %6 = load ptr, ptr %0, align 8
  tail call swiftcc void @swift_task_dealloc(ptr nonnull %5) #12
  tail call void @llvm.lifetime.end.p0(i64 -1, ptr nonnull %5)
  %7 = getelementptr inbounds nuw i8, ptr %6, i64 8
  %8 = load ptr, ptr %7, align 8
  musttail call swifttailcc void %8(ptr swiftasync %6, ptr swiftself null) #5
  ret void
}

; Function Attrs: noinline
define linkonce_odr hidden swiftcc ptr @"$ss12_ArrayBufferV20_consumeAndCreateNew14bufferIsUnique15minimumCapacity13growForAppendAByxGSb_SiSbtF4null6WindowV_Tg5"(i1 %0, i64 %1, i1 %2, ptr %3) local_unnamed_addr #11 {
  %5 = getelementptr inbounds nuw i8, ptr %3, i64 16
  br i1 %2, label %6, label %17

6:                                                ; preds = %4
  %7 = getelementptr inbounds nuw i8, ptr %3, i64 24
  %8 = load i64, ptr %7, align 8
  %9 = lshr i64 %8, 1
  %10 = icmp slt i64 %9, %1
  br i1 %10, label %11, label %17

11:                                               ; preds = %6
  %12 = add nuw i64 %9, 4611686018427387904
  %13 = icmp slt i64 %12, 0
  br i1 %13, label %48, label %14, !prof !44

14:                                               ; preds = %11
  %15 = and i64 %8, -2
  %16 = tail call i64 @llvm.smax.i64(i64 %15, i64 %1)
  br label %17

17:                                               ; preds = %6, %14, %4
  %18 = phi i64 [ %1, %4 ], [ %16, %14 ], [ %9, %6 ]
  %19 = load i64, ptr %5, align 8, !range !43
  %20 = tail call i64 @llvm.smax.i64(i64 %18, i64 %19)
  %21 = icmp eq i64 %20, 0
  br i1 %21, label %33, label %22

22:                                               ; preds = %17
  %23 = tail call ptr @__swift_instantiateConcreteTypeFromMangledNameV2(ptr nonnull @"$ss23_ContiguousArrayStorageCy4null6WindowVGMd", ptr nonnull @"$ss23_ContiguousArrayStorageCy4null6WindowVGMR") #41
  %24 = shl i64 %20, 3
  %25 = add i64 %24, 32
  %26 = tail call noalias ptr @swift_allocObject(ptr %23, i64 %25, i64 7) #5
  %27 = tail call i64 @malloc_size(ptr noundef %26) #46, !clang.arc.no_objc_arc_exceptions !41
  %28 = add nsw i64 %27, -32
  %29 = sdiv i64 %28, 8
  %30 = shl nsw i64 %29, 1
  %31 = getelementptr inbounds nuw i8, ptr %26, i64 16
  store i64 %19, ptr %31, align 8
  %32 = getelementptr inbounds nuw i8, ptr %26, i64 24
  store i64 %30, ptr %32, align 8
  br label %33

33:                                               ; preds = %17, %22
  %34 = phi ptr [ %26, %22 ], [ @_swiftEmptyArrayStorage, %17 ]
  %35 = getelementptr inbounds nuw i8, ptr %34, i64 32
  %36 = getelementptr inbounds nuw i8, ptr %3, i64 32
  br i1 %0, label %37, label %45

37:                                               ; preds = %33
  %38 = getelementptr inbounds nuw %T4null6WindowV, ptr %36, i64 %19
  %39 = icmp ult ptr %35, %38
  %40 = icmp eq ptr %34, %3
  %41 = select i1 %40, i1 %39, i1 false
  br i1 %41, label %44, label %42

42:                                               ; preds = %37
  %43 = shl nuw i64 %19, 3
  tail call void @llvm.memmove.p0.p0.i64(ptr nonnull align 8 %35, ptr nonnull align 8 %36, i64 %43, i1 false)
  br label %44

44:                                               ; preds = %37, %42
  store i64 0, ptr %5, align 8
  br label %47

45:                                               ; preds = %33
  %46 = shl nuw i64 %19, 3
  tail call void @llvm.memcpy.p0.p0.i64(ptr nonnull align 8 %35, ptr nonnull align 8 %36, i64 %46, i1 false)
  br label %47

47:                                               ; preds = %44, %45
  tail call void @swift_bridgeObjectRelease(ptr nonnull %3) #5
  ret ptr %34

48:                                               ; preds = %11
  tail call void @llvm.trap() #43
  unreachable
}

define linkonce_odr hidden swiftcc void @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLC6streamADyxGScSyxG_tcfcyyYacfU_ySayxGzYbXEfU_AA6WindowV_TG5"(ptr noalias sret(%swift.opaque) captures(none) %0, ptr captures(none) dereferenceable(8) %1, ptr noalias captures(none) dereferenceable(8) %2, ptr swiftself %3, ptr noalias swifterror captures(none) dereferenceable(8) %4) local_unnamed_addr #1 {
  %6 = load i64, ptr %2, align 8
  %7 = load ptr, ptr %1, align 8
  %8 = tail call zeroext i1 @swift_isUniquelyReferenced_nonNull_native(ptr %7) #44
  br i1 %8, label %14, label %9, !prof !45

9:                                                ; preds = %5
  %10 = getelementptr inbounds nuw i8, ptr %7, i64 16
  %11 = load i64, ptr %10, align 8, !range !43
  %12 = add nuw nsw i64 %11, 1
  %13 = tail call swiftcc ptr @"$ss12_ArrayBufferV20_consumeAndCreateNew14bufferIsUnique15minimumCapacity13growForAppendAByxGSb_SiSbtF4null6WindowV_Tg5"(i1 false, i64 %12, i1 true, ptr %7) #39
  br label %14

14:                                               ; preds = %5, %9
  %15 = phi ptr [ %13, %9 ], [ %7, %5 ]
  %16 = getelementptr inbounds nuw i8, ptr %15, i64 16
  %17 = load i64, ptr %16, align 8, !range !43
  %18 = getelementptr inbounds nuw i8, ptr %15, i64 24
  %19 = load i64, ptr %18, align 8
  %20 = lshr i64 %19, 1
  %21 = add nuw nsw i64 %17, 1
  %22 = icmp samesign ugt i64 %20, %17
  br i1 %22, label %26, label %23, !prof !45

23:                                               ; preds = %14
  %24 = icmp ugt i64 %19, 1
  %25 = tail call swiftcc ptr @"$ss12_ArrayBufferV20_consumeAndCreateNew14bufferIsUnique15minimumCapacity13growForAppendAByxGSb_SiSbtF4null6WindowV_Tg5"(i1 %24, i64 %21, i1 true, ptr nonnull %15) #39
  br label %26

26:                                               ; preds = %14, %23
  %27 = phi ptr [ %25, %23 ], [ %15, %14 ]
  %28 = getelementptr inbounds nuw i8, ptr %27, i64 16
  store i64 %21, ptr %28, align 8
  %29 = getelementptr inbounds nuw i8, ptr %27, i64 32
  %30 = getelementptr inbounds nuw %T4null6WindowV, ptr %29, i64 %17
  store i64 %6, ptr %30, align 8
  store ptr %27, ptr %1, align 8
  ret void
}

; Function Attrs: noinline presplitcoroutine
define internal swifttailcc void @"$s4null10ShapeTestsV09$s4null10bC47V5shape4TestfMp_25generator51037c1b14198448fMu_33_33B5CAB58C018CD4C6535CC4D1011521LL7Testing4TestVyYaYbFZyyYaYbKcfu_Tf4d_n"(ptr swiftasync %0) #3 {
  %2 = call token @llvm.coro.id.async(i32 16, i32 16, i32 0, ptr nonnull @"$s4null10ShapeTestsV09$s4null10bC47V5shape4TestfMp_25generator51037c1b14198448fMu_33_33B5CAB58C018CD4C6535CC4D1011521LL7Testing4TestVyYaYbFZyyYaYbKcfu_Tf4d_nTu")
  %3 = call ptr @llvm.coro.begin(token %2, ptr null)
  %4 = load i32, ptr @"$s4null10ShapeTestsV5shapeyyYaKFTf4d_nTu", align 8
  %5 = sext i32 %4 to i64
  %6 = add i64 %5, ptrtoint (ptr @"$s4null10ShapeTestsV5shapeyyYaKFTf4d_nTu" to i64)
  %7 = inttoptr i64 %6 to ptr
  %8 = load i32, ptr getelementptr inbounds nuw (i8, ptr @"$s4null10ShapeTestsV5shapeyyYaKFTf4d_nTu", i64 4), align 4
  %9 = zext i32 %8 to i64
  %10 = call swiftcc ptr @swift_task_alloc(i64 %9) #12
  call void @llvm.lifetime.start.p0(i64 -1, ptr %10)
  store ptr %0, ptr %10, align 8
  %11 = call ptr @llvm.coro.async.resume()
  %12 = getelementptr inbounds nuw i8, ptr %10, i64 8
  store ptr %11, ptr %12, align 8
  %13 = call { ptr, ptr } (i32, ptr, ptr, ...) @llvm.coro.suspend.async.sl_p0p0s(i32 256, ptr %11, ptr nonnull @__swift_async_resume_project_context, ptr nonnull @"$s4null10ShapeTestsV09$s4null10bC47V5shape4TestfMp_25generator51037c1b14198448fMu_33_33B5CAB58C018CD4C6535CC4D1011521LL7Testing4TestVyYaYbFZyyYaYbKcfu_Tf4d_n.0", ptr %7, ptr nonnull %10)
  %14 = extractvalue { ptr, ptr } %13, 0
  %15 = load ptr, ptr %14, align 8
  %16 = extractvalue { ptr, ptr } %13, 1
  call swiftcc void @swift_task_dealloc(ptr nonnull %10) #12
  call void @llvm.lifetime.end.p0(i64 -1, ptr nonnull %10)
  %17 = icmp eq ptr %16, null
  br i1 %17, label %18, label %22

18:                                               ; preds = %1
  %19 = getelementptr inbounds nuw i8, ptr %15, i64 8
  %20 = load ptr, ptr %19, align 8
  %21 = call i1 (ptr, i1, ...) @llvm.coro.end.async(ptr %3, i1 false, ptr nonnull @"$s4null10ShapeTestsV09$s4null10bC47V5shape4TestfMp_25generator51037c1b14198448fMu_33_33B5CAB58C018CD4C6535CC4D1011521LL7Testing4TestVyYaYbFZyyYaYbKcfu_Tf4d_n.0.17", ptr %20, ptr %15, ptr null) #42
  unreachable

22:                                               ; preds = %1
  %23 = getelementptr inbounds nuw i8, ptr %15, i64 8
  %24 = load ptr, ptr %23, align 8
  %25 = call i1 (ptr, i1, ...) @llvm.coro.end.async(ptr %3, i1 false, ptr nonnull @"$s4null10ShapeTestsV09$s4null10bC47V5shape4TestfMp_25generator51037c1b14198448fMu_33_33B5CAB58C018CD4C6535CC4D1011521LL7Testing4TestVyYaYbFZyyYaYbKcfu_Tf4d_n.0.16", ptr %24, ptr %15, ptr nonnull %16) #42
  unreachable
}

define internal swiftcc { i64, ptr } @"$s4null10ShapeTestsV10missReport33_33B5CAB58C018CD4C6535CC4D1011521LL14eventsObserved11subscribersSSSi_SitFZTf4nnd_n"(i64 range(i64 0, 9223372036854775807) %0, i64 %1) unnamed_addr #1 {
  unreachable
}

; Function Attrs: noinline presplitcoroutine
define linkonce_odr hidden swifttailcc void @"$s4null10ShapeTestsV5shapeyyYaKFTf4d_n"(ptr swiftasync %0) #3 {
  %2 = alloca %T4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLCyAA6WindowVG, align 8
  %3 = alloca [24 x i8], align 16
  %4 = alloca [48 x i8], align 16
  %5 = call token @llvm.coro.id.async(i32 16, i32 16, i32 0, ptr nonnull @"$s4null10ShapeTestsV5shapeyyYaKFTf4d_nTu")
  %6 = call ptr @llvm.coro.begin(token %5, ptr null)
  %7 = call swiftcc %swift.metadata_response @"$s7Testing14SourceLocationVMa"(i64 0) #40
  %8 = extractvalue %swift.metadata_response %7, 0
  %9 = getelementptr inbounds i8, ptr %8, i64 -8
  %10 = load ptr, ptr %9, align 8, !invariant.load !41, !dereferenceable !42
  %11 = getelementptr inbounds nuw i8, ptr %10, i64 64
  %12 = load i64, ptr %11, align 8, !invariant.load !41
  %13 = add i64 %12, 15
  %14 = and i64 %13, -16
  %15 = call swiftcc ptr @swift_task_alloc(i64 %14) #12
  call void @llvm.lifetime.start.p0(i64 -1, ptr %15)
  %16 = call swiftcc %swift.metadata_response @"$s7Testing12__ExpressionVMa"(i64 0) #40
  %17 = extractvalue %swift.metadata_response %16, 0
  %18 = getelementptr inbounds i8, ptr %17, i64 -8
  %19 = load ptr, ptr %18, align 8, !invariant.load !41, !dereferenceable !42
  %20 = getelementptr inbounds nuw i8, ptr %19, i64 64
  %21 = load i64, ptr %20, align 8, !invariant.load !41
  %22 = add i64 %21, 15
  %23 = and i64 %22, -16
  %24 = call swiftcc ptr @swift_task_alloc(i64 %23) #12
  call void @llvm.lifetime.start.p0(i64 -1, ptr %24)
  %25 = call ptr @__swift_instantiateConcreteTypeFromMangledNameV2(ptr nonnull @"$sScS12ContinuationV15BufferingPolicyOy4null6WindowV__GMd", ptr nonnull @"$sScS12ContinuationV15BufferingPolicyOy4null6WindowV__GMR") #41
  %26 = getelementptr inbounds i8, ptr %25, i64 -8
  %27 = load ptr, ptr %26, align 8, !invariant.load !41, !dereferenceable !42
  %28 = getelementptr inbounds nuw i8, ptr %27, i64 64
  %29 = load i64, ptr %28, align 8, !invariant.load !41
  %30 = add i64 %29, 15
  %31 = and i64 %30, -16
  %32 = call swiftcc ptr @swift_task_alloc(i64 %31) #12
  call void @llvm.lifetime.start.p0(i64 -1, ptr %32)
  %33 = call ptr @__swift_instantiateConcreteTypeFromMangledNameV2(ptr nonnull @"$sScS12ContinuationVy4null6WindowV_GMd", ptr nonnull @"$sScS12ContinuationVy4null6WindowV_GMR") #41
  %34 = getelementptr inbounds i8, ptr %33, i64 -8
  %35 = load ptr, ptr %34, align 8, !invariant.load !41, !dereferenceable !42
  %36 = getelementptr inbounds nuw i8, ptr %35, i64 64
  %37 = load i64, ptr %36, align 8, !invariant.load !41
  %38 = add i64 %37, 15
  %39 = and i64 %38, -16
  %40 = call swiftcc ptr @swift_task_alloc(i64 %39) #12
  call void @llvm.lifetime.start.p0(i64 -1, ptr %40)
  %41 = call ptr @__swift_instantiateConcreteTypeFromMangledNameV2(ptr nonnull @"$sScSy4null6WindowVGMd", ptr nonnull @"$sScSy4null6WindowVGMR") #41
  %42 = getelementptr inbounds i8, ptr %41, i64 -8
  %43 = load ptr, ptr %42, align 8, !invariant.load !41, !dereferenceable !42
  %44 = getelementptr inbounds nuw i8, ptr %43, i64 64
  %45 = load i64, ptr %44, align 8, !invariant.load !41
  %46 = add i64 %45, 15
  %47 = and i64 %46, -16
  %48 = call swiftcc ptr @swift_task_alloc(i64 %47) #12
  call void @llvm.lifetime.start.p0(i64 -1, ptr %48)
  %49 = call swiftcc ptr @swift_task_alloc(i64 %47) #12
  call void @llvm.lifetime.start.p0(i64 -1, ptr %49)
  %50 = call ptr @llvm.coro.async.resume()
  %51 = call { ptr } (i32, ptr, ptr, ...) @llvm.coro.suspend.async.sl_p0s(i32 0, ptr %50, ptr nonnull @__swift_async_resume_get_context, ptr nonnull @"$s4null10ShapeTestsV5shapeyyYaKFTf4d_n.1", ptr %50, i64 0, i64 0, ptr %0)
  %52 = extractvalue { ptr } %51, 0
  %53 = load i32, ptr @"$sScS12ContinuationV15BufferingPolicyO9unboundedyADyx__GAFmlFWC", align 4
  %54 = getelementptr inbounds nuw i8, ptr %27, i64 104
  %55 = load ptr, ptr %54, align 8, !invariant.load !41
  call void %55(ptr noalias %32, i32 %53, ptr %25) #5
  call swiftcc void @"$sScS10makeStream2of15bufferingPolicyScSyxG6stream_ScS12ContinuationVyx_G12continuationtxm_AG09BufferingE0Oyx__GtFZ"(ptr noalias %49, ptr noalias %40, ptr nonnull getelementptr inbounds nuw (i8, ptr @"$s4null6WindowVMf", i64 16), ptr noalias %32, ptr nonnull getelementptr inbounds nuw (i8, ptr @"$s4null6WindowVMf", i64 16))
  %56 = getelementptr inbounds nuw i8, ptr %27, i64 8
  %57 = load ptr, ptr %56, align 8, !invariant.load !41
  call void %57(ptr noalias %32, ptr %25) #5
  %58 = call swiftcc %swift.metadata_response @"$s4null8RegistryCMa"(i64 0) #40
  %59 = extractvalue %swift.metadata_response %58, 0
  %60 = call noalias ptr @swift_allocObject(ptr %59, i64 112, i64 15) #5
  call swiftcc void @swift_defaultActor_initialize(ptr %60) #5
  %61 = getelementptr inbounds nuw i8, ptr %43, i64 16
  %62 = load ptr, ptr %61, align 8, !invariant.load !41
  %63 = call ptr %62(ptr noalias %48, ptr noalias %49, ptr %41) #5
  %64 = call ptr @__swift_instantiateConcreteTypeFromMangledNameV2(ptr nonnull @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLCyAA6WindowVGMd", ptr nonnull @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLCyAA6WindowVGMR") #41
  %65 = call ptr @swift_initStackObject(ptr %64, ptr nonnull %2) #44
  %66 = call swiftcc ptr @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLC6streamADyxGScSyxG_tcfcAA6WindowV_Tg5"(ptr noalias %48, ptr swiftself %65)
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %3)
  %67 = getelementptr inbounds nuw i8, ptr %3, i64 16
  store ptr %40, ptr %67, align 8
  %68 = load i32, ptr getelementptr inbounds nuw (i8, ptr @"$s4null10ShapeTestsV5shapeyyYaKF7windowsL_2ofs10ArraySliceVyAA6WindowVGyyKXE_tYaKFTu", i64 4), align 4
  %69 = zext i32 %68 to i64
  %70 = call swiftcc ptr @swift_task_alloc(i64 %69) #12
  call void @llvm.lifetime.start.p0(i64 -1, ptr %70)
  store ptr %52, ptr %70, align 8
  %71 = call ptr @llvm.coro.async.resume()
  %72 = getelementptr inbounds nuw i8, ptr %70, i64 8
  store ptr %71, ptr %72, align 8
  %73 = call { ptr, ptr, ptr, i64, i64, ptr } (i32, ptr, ptr, ...) @llvm.coro.suspend.async.sl_p0p0p0i64i64p0s(i32 1280, ptr %71, ptr nonnull @__swift_async_resume_project_context, ptr nonnull @"$s4null10ShapeTestsV5shapeyyYaKFTf4d_n.0", ptr nonnull @"$s4null10ShapeTestsV5shapeyyYaKF7windowsL_2ofs10ArraySliceVyAA6WindowVGyyKXE_tYaKF", ptr nonnull %70, ptr nonnull @"$s4null10ShapeTestsV5shapeyyYaKFyyXEfU_TA", ptr nonnull %3, ptr %66, ptr %60)
  %74 = extractvalue { ptr, ptr, ptr, i64, i64, ptr } %73, 0
  %75 = load ptr, ptr %74, align 8
  %76 = extractvalue { ptr, ptr, ptr, i64, i64, ptr } %73, 1
  %77 = extractvalue { ptr, ptr, ptr, i64, i64, ptr } %73, 2
  %78 = extractvalue { ptr, ptr, ptr, i64, i64, ptr } %73, 3
  %79 = extractvalue { ptr, ptr, ptr, i64, i64, ptr } %73, 4
  %80 = extractvalue { ptr, ptr, ptr, i64, i64, ptr } %73, 5
  call swiftcc void @swift_task_dealloc(ptr nonnull %70) #12
  call void @llvm.lifetime.end.p0(i64 -1, ptr nonnull %70)
  %81 = icmp eq ptr %80, null
  br i1 %81, label %82, label %134

82:                                               ; preds = %1
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %3)
  %83 = call ptr @llvm.coro.async.resume()
  %84 = call { ptr } (i32, ptr, ptr, ...) @llvm.coro.suspend.async.sl_p0s(i32 0, ptr %83, ptr nonnull @__swift_async_resume_get_context, ptr nonnull @"$s4null10ShapeTestsV5shapeyyYaKFTf4d_n.1", ptr %83, i64 0, i64 0, ptr %75)
  %85 = extractvalue { ptr } %84, 0
  %86 = lshr i64 %79, 1
  br label %87

87:                                               ; preds = %94, %82
  %88 = phi i64 [ %78, %82 ], [ %95, %94 ]
  %89 = icmp eq i64 %88, %86
  br i1 %89, label %100, label %90

90:                                               ; preds = %87
  %91 = icmp slt i64 %88, %78
  %92 = icmp sge i64 %88, %86
  %93 = or i1 %91, %92
  br i1 %93, label %145, label %94, !prof !44

94:                                               ; preds = %90
  %95 = add i64 %88, 1
  %96 = getelementptr inbounds %T4null6WindowV, ptr %77, i64 %88
  %97 = load i64, ptr %96, align 8
  %98 = and i64 %97, -9223372036854775807
  %99 = icmp eq i64 %98, 1
  br i1 %99, label %87, label %100

100:                                              ; preds = %94, %87
  %101 = or i64 sub (i64 ptrtoint (ptr @".str.38.first.allSatisfy { $0.holdsStructure }" to i64), i64 32), -9223372036854775808
  %102 = inttoptr i64 %101 to ptr
  call swiftcc void @"$s7Testing12__ExpressionV16__fromSyntaxNodeyACSSFZ"(ptr noalias sret(%swift.opaque) %24, i64 -3458764513820540890, ptr nonnull %102)
  call void @llvm.lifetime.start.p0(i64 48, ptr nonnull %4)
  %103 = getelementptr inbounds nuw i8, ptr %4, i64 16
  store ptr %76, ptr %103, align 8
  %104 = getelementptr inbounds nuw i8, ptr %4, i64 24
  store ptr %77, ptr %104, align 8
  %105 = getelementptr inbounds nuw i8, ptr %4, i64 32
  store i64 %78, ptr %105, align 8
  %106 = getelementptr inbounds nuw i8, ptr %4, i64 40
  store i64 %79, ptr %106, align 8
  call swiftcc void @"$s7Testing14SourceLocationV6__here6fileID0E4Path4line6columnACSS_SSS2itFZ"(ptr noalias sret(%swift.opaque) %15, i64 3621868471390598510, ptr nonnull inttoptr (i64 -1296908709477780690 to ptr), i64 7379560801003258742, ptr nonnull inttoptr (i64 -1657324662872342412 to ptr), i64 39, i64 9)
  %107 = call swiftcc { i64, i8 } @"$s7Testing12__checkValue_10expression0D25WithCapturedRuntimeValues26mismatchedErrorDescription10difference0i13ExitConditionK08comments10isRequired14sourceLocations6ResultOyyts0J0_pGSb_AA12__ExpressionVAPSgyXKSSSgyXKARyXKARyXKSayAA7CommentVGyXKSbAA06SourceS0VtF"(i1 %89, ptr noalias %24, ptr nonnull @"$s4null10ShapeTestsV5shapeyyYaKF7Testing12__ExpressionVSgyXEfu2_", ptr null, ptr nonnull @"$s4null10ShapeTestsV5shapeyyYaKFSSSgyXEfu3_", ptr null, ptr nonnull @"$s4null10ShapeTestsV5shapeyyYaKFSSSgyXEfu4_", ptr null, ptr nonnull @"$s4null10ShapeTestsV5shapeyyYaKFSSSgyXEfu5_", ptr null, ptr nonnull @"$s4null10ShapeTestsV5shapeyyYaKFSay7Testing7CommentVGyXEfu6_TA", ptr nonnull %4, i1 false, ptr noalias %15)
  %108 = extractvalue { i64, i8 } %107, 0
  %109 = extractvalue { i64, i8 } %107, 1
  call void @"$ss6ResultOyyts5Error_pGWOe"(i64 %108, i8 %109)
  %110 = getelementptr inbounds nuw i8, ptr %10, i64 8
  %111 = load ptr, ptr %110, align 8, !invariant.load !41
  call void %111(ptr noalias %15, ptr %8) #5
  %112 = getelementptr inbounds nuw i8, ptr %19, i64 8
  %113 = load ptr, ptr %112, align 8, !invariant.load !41
  call void %113(ptr noalias %24, ptr %17) #5
  call void @llvm.lifetime.end.p0(i64 48, ptr nonnull %4)
  %114 = getelementptr inbounds nuw i8, ptr %66, i64 24
  %115 = load ptr, ptr %114, align 8
  %116 = getelementptr inbounds nuw i8, ptr %115, i64 16
  %117 = getelementptr inbounds nuw i8, ptr %115, i64 24
  call void @os_unfair_lock_lock(ptr nonnull %117)
  %118 = load i64, ptr %116, align 8
  %119 = icmp eq i64 %118, 0
  br i1 %119, label %123, label %120

120:                                              ; preds = %100
  %121 = inttoptr i64 %118 to ptr
  %122 = call ptr @swift_retain(ptr nonnull returned %121) #44
  call swiftcc void @"$sScT6cancelyyF"(ptr nonnull %121, ptr nonnull getelementptr inbounds nuw (i8, ptr @"$sytN", i64 8), ptr nonnull @"$ss5NeverON", ptr nonnull @"$ss5NeverOs5ErrorsWP")
  call void @swift_release(ptr nonnull %121) #5
  br label %123

123:                                              ; preds = %100, %120
  call void @os_unfair_lock_unlock(ptr nonnull %117)
  call fastcc void @__swift_fixLifetime(ptr %115) #5
  %124 = call ptr @llvm.coro.async.resume()
  %125 = call { ptr } (i32, ptr, ptr, ...) @llvm.coro.suspend.async.sl_p0s(i32 0, ptr %124, ptr nonnull @__swift_async_resume_get_context, ptr nonnull @"$s4null10ShapeTestsV5shapeyyYaKFTf4d_n.1", ptr %124, i64 0, i64 0, ptr %85)
  %126 = extractvalue { ptr } %125, 0
  call void @swift_release(ptr %60) #5
  call void @swift_release(ptr %66) #5
  call void @swift_unknownObjectRelease(ptr %76) #5
  %127 = getelementptr inbounds nuw i8, ptr %43, i64 8
  %128 = load ptr, ptr %127, align 8, !invariant.load !41
  call void %128(ptr noalias %49, ptr %41) #5
  call void @llvm.lifetime.end.p0(i64 -1, ptr %65)
  %129 = getelementptr inbounds nuw i8, ptr %35, i64 8
  %130 = load ptr, ptr %129, align 8, !invariant.load !41
  call void %130(ptr noalias %40, ptr %33) #5
  call void @llvm.lifetime.end.p0(i64 -1, ptr %49)
  call swiftcc void @swift_task_dealloc(ptr %49) #12
  call void @llvm.lifetime.end.p0(i64 -1, ptr %48)
  call swiftcc void @swift_task_dealloc(ptr %48) #12
  call void @llvm.lifetime.end.p0(i64 -1, ptr %40)
  call swiftcc void @swift_task_dealloc(ptr %40) #12
  call void @llvm.lifetime.end.p0(i64 -1, ptr %32)
  call swiftcc void @swift_task_dealloc(ptr %32) #12
  call void @llvm.lifetime.end.p0(i64 -1, ptr %24)
  call swiftcc void @swift_task_dealloc(ptr %24) #12
  call void @llvm.lifetime.end.p0(i64 -1, ptr %15)
  call swiftcc void @swift_task_dealloc(ptr %15) #12
  %131 = getelementptr inbounds nuw i8, ptr %126, i64 8
  %132 = load ptr, ptr %131, align 8
  %133 = call i1 (ptr, i1, ...) @llvm.coro.end.async(ptr %6, i1 false, ptr nonnull @"$s4null10ShapeTestsV5shapeyyYaKFTf4d_n.0.4", ptr %132, ptr %126, ptr null) #42
  unreachable

134:                                              ; preds = %1
  call void @llvm.lifetime.end.p0(i64 24, ptr nonnull %3)
  %135 = call ptr @llvm.coro.async.resume()
  %136 = call { ptr } (i32, ptr, ptr, ...) @llvm.coro.suspend.async.sl_p0s(i32 0, ptr %135, ptr nonnull @__swift_async_resume_get_context, ptr nonnull @"$s4null10ShapeTestsV5shapeyyYaKFTf4d_n.1", ptr %135, i64 0, i64 0, ptr %75)
  %137 = extractvalue { ptr } %136, 0
  call void @swift_release(ptr %60) #5
  call void @swift_release(ptr %66) #5
  %138 = getelementptr inbounds nuw i8, ptr %43, i64 8
  %139 = load ptr, ptr %138, align 8, !invariant.load !41
  call void %139(ptr noalias %49, ptr %41) #5
  call void @llvm.lifetime.end.p0(i64 -1, ptr %65)
  %140 = getelementptr inbounds nuw i8, ptr %35, i64 8
  %141 = load ptr, ptr %140, align 8, !invariant.load !41
  call void %141(ptr noalias %40, ptr %33) #5
  call void @llvm.lifetime.end.p0(i64 -1, ptr %49)
  call swiftcc void @swift_task_dealloc(ptr %49) #12
  call void @llvm.lifetime.end.p0(i64 -1, ptr %48)
  call swiftcc void @swift_task_dealloc(ptr %48) #12
  call void @llvm.lifetime.end.p0(i64 -1, ptr %40)
  call swiftcc void @swift_task_dealloc(ptr %40) #12
  call void @llvm.lifetime.end.p0(i64 -1, ptr %32)
  call swiftcc void @swift_task_dealloc(ptr %32) #12
  call void @llvm.lifetime.end.p0(i64 -1, ptr %24)
  call swiftcc void @swift_task_dealloc(ptr %24) #12
  call void @llvm.lifetime.end.p0(i64 -1, ptr %15)
  call swiftcc void @swift_task_dealloc(ptr %15) #12
  %142 = getelementptr inbounds nuw i8, ptr %137, i64 8
  %143 = load ptr, ptr %142, align 8
  %144 = call i1 (ptr, i1, ...) @llvm.coro.end.async(ptr %6, i1 false, ptr nonnull @"$s4null10ShapeTestsV5shapeyyYaKFTf4d_n.0.3", ptr %143, ptr %137, ptr nonnull %80) #42
  unreachable

145:                                              ; preds = %90
  call void @llvm.trap() #43
  unreachable
}

; Function Attrs: nounwind memory(inaccessiblemem: readwrite)
declare swiftcc ptr @swift_task_alloc(i64) local_unnamed_addr #12

; Function Attrs: noduplicate nomerge nounwind
declare ptr @llvm.coro.async.resume() #13

; Function Attrs: alwaysinline nounwind
define linkonce_odr hidden ptr @__swift_async_resume_project_context(ptr %0) #14 {
  %2 = load ptr, ptr %0, align 8
  %3 = tail call ptr @llvm.swift.async.context.addr()
  store ptr %2, ptr %3, align 8
  ret ptr %2
}

; Function Attrs: nounwind
declare ptr @llvm.swift.async.context.addr() #5

; Function Attrs: alwaysinline nounwind
define internal swifttailcc void @"$s4null10ShapeTestsV5shapeyyYaKF.0"(ptr readonly captures(none) %0, ptr %1) #15 {
  musttail call swifttailcc void %0(ptr swiftasync %1) #5
  ret void
}

; Function Attrs: noduplicate nomerge nounwind
declare { ptr, ptr } @llvm.coro.suspend.async.sl_p0p0s(i32, ptr, ptr, ...) #13

; Function Attrs: nounwind memory(inaccessiblemem: readwrite)
declare swiftcc void @swift_task_dealloc(ptr) local_unnamed_addr #12

; Function Attrs: alwaysinline nounwind
define internal swifttailcc void @"$s4null10ShapeTestsV5shapeyyYaKF.0.1"(ptr readonly captures(none) %0, ptr %1, ptr %2) #15 {
  musttail call swifttailcc void %0(ptr swiftasync %1, ptr swiftself %2) #5
  ret void
}

; Function Attrs: nounwind
declare i1 @llvm.coro.end.async(ptr, i1, ...) #5

; Function Attrs: alwaysinline nounwind
define internal swifttailcc void @"$s4null10ShapeTestsV5shapeyyYaKF.0.2"(ptr readonly captures(none) %0, ptr %1, ptr %2) #15 {
  musttail call swifttailcc void %0(ptr swiftasync %1, ptr swiftself %2) #5
  ret void
}

; Function Attrs: mustprogress nofree noinline norecurse nosync nounwind willreturn memory(none)
define hidden swiftcc %swift.metadata_response @"$s4null6WindowVMa"(i64 %0) #16 {
  ret %swift.metadata_response { ptr getelementptr inbounds (<{ ptr, ptr, i64, ptr, i32, [4 x i8] }>, ptr @"$s4null6WindowVMf", i32 0, i32 2), i64 0 }
}

; Function Attrs: nofree noinline nosync nounwind memory(none)
define hidden swiftcc %swift.metadata_response @"$s4null8RegistryCMa"(i64 %0) #17 {
  %2 = tail call ptr @objc_opt_self(ptr nonnull getelementptr inbounds nuw (i8, ptr @"$s4null8RegistryCMf", i64 24)) #5
  %3 = insertvalue %swift.metadata_response undef, ptr %2, 0
  %4 = insertvalue %swift.metadata_response %3, i64 0, 1
  ret %swift.metadata_response %4
}

; Function Attrs: nounwind
declare ptr @objc_opt_self(ptr) local_unnamed_addr #5

; Function Attrs: noinline nounwind memory(none)
define hidden swiftcc %swift.metadata_response @"$s4null10ShapeTestsVMa"(i64 %0) #18 {
  ret %swift.metadata_response { ptr getelementptr inbounds (<{ ptr, ptr, i64, ptr }>, ptr @"$s4null10ShapeTestsVMf", i32 0, i32 2), i64 0 }
}

; Function Attrs: nounwind
define internal ptr @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLCMi"(ptr %0, ptr %1, ptr %2) #2 {
  %4 = call ptr @swift_allocateGenericClassMetadata(ptr %0, ptr %1, ptr %2) #5
  ret ptr %4
}

; Function Attrs: nounwind
define internal swiftcc %swift.metadata_response @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLCMr"(ptr %0, ptr %1, ptr %2) #2 {
  %4 = alloca [2 x ptr], align 8
  %5 = getelementptr inbounds nuw i8, ptr %0, i64 88
  call void @llvm.lifetime.start.p0(i64 16, ptr nonnull %4)
  store ptr getelementptr inbounds nuw (i8, ptr @"$sBoWV", i64 64), ptr %4, align 8
  %6 = getelementptr inbounds nuw i8, ptr %4, i64 8
  store ptr getelementptr inbounds nuw (i8, ptr @"$sBoWV", i64 64), ptr %6, align 8
  %7 = call swiftcc %swift.metadata_response @swift_initClassMetadata2(ptr %0, i64 0, i64 2, ptr nonnull %4, ptr nonnull %5) #5
  %8 = extractvalue %swift.metadata_response %7, 0
  %9 = extractvalue %swift.metadata_response %7, 1
  %10 = icmp eq ptr %8, null
  br i1 %10, label %11, label %12

11:                                               ; preds = %3
  call void @llvm.lifetime.end.p0(i64 16, ptr nonnull %4)
  br label %12

12:                                               ; preds = %11, %3
  %13 = phi ptr [ %8, %3 ], [ null, %11 ]
  %14 = phi i64 [ %9, %3 ], [ 0, %11 ]
  %15 = insertvalue %swift.metadata_response undef, ptr %13, 0
  %16 = insertvalue %swift.metadata_response %15, i64 %14, 1
  ret %swift.metadata_response %16
}

; Function Attrs: noinline nounwind memory(none)
define internal swiftcc %swift.metadata_response @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLCMa"(i64 %0, ptr %1) #18 {
  %3 = call swiftcc %swift.metadata_response @__swift_instantiateGenericMetadata(i64 %0, ptr %1, ptr undef, ptr undef, ptr nonnull @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLCMn") #40
  ret %swift.metadata_response %3
}

; Function Attrs: nounwind
declare ptr @swift_allocateGenericClassMetadata(ptr, ptr, ptr) local_unnamed_addr #5

; Function Attrs: nounwind
declare swiftcc %swift.metadata_response @swift_initClassMetadata2(ptr, i64, i64, ptr, ptr) local_unnamed_addr #5

declare extern_weak void @"_swift_FORCE_LOAD_$_swiftObjectiveC"()

declare extern_weak void @"_swift_FORCE_LOAD_$_swift_Builtin_float"()

declare extern_weak void @"_swift_FORCE_LOAD_$_swiftFoundation"()

declare extern_weak void @"_swift_FORCE_LOAD_$_swiftCoreFoundation"()

declare extern_weak void @"_swift_FORCE_LOAD_$_swiftDispatch"()

declare extern_weak void @"_swift_FORCE_LOAD_$_swiftXPC"()

declare extern_weak void @"_swift_FORCE_LOAD_$_swiftIOKit"()

declare extern_weak void @"_swift_FORCE_LOAD_$_swiftos"()

; Function Attrs: nounwind
declare void @swift_deallocClassInstance(ptr, i64, i64) local_unnamed_addr #5

; Function Attrs: nounwind
declare void @swift_release(ptr) local_unnamed_addr #5

declare swiftcc %swift.metadata_response @"$s7Testing14SourceLocationVMa"(i64) local_unnamed_addr #1

declare swiftcc %swift.metadata_response @"$s7Testing12__ExpressionVMa"(i64) local_unnamed_addr #1

; Function Attrs: mustprogress nofree noinline nounwind willreturn memory(read)
define linkonce_odr hidden ptr @__swift_instantiateConcreteTypeFromMangledNameV2(ptr %0, ptr %1) local_unnamed_addr #19 {
  %3 = load atomic ptr, ptr %0 monotonic, align 8
  %4 = icmp eq ptr %3, null
  %5 = ptrtoint ptr %3 to i64
  %6 = and i64 %5, 1
  %7 = icmp ne i64 %6, 0
  %8 = or i1 %4, %7
  br i1 %8, label %11, label %9

9:                                                ; preds = %11, %2
  %10 = phi ptr [ %3, %2 ], [ %19, %11 ]
  ret ptr %10

11:                                               ; preds = %2
  %12 = load i64, ptr %1, align 8
  %13 = ashr i64 %12, 32
  %14 = shl i64 %12, 32
  %15 = ashr exact i64 %14, 32
  %16 = ptrtoint ptr %1 to i64
  %17 = add i64 %15, %16
  %18 = inttoptr i64 %17 to ptr
  %19 = tail call swiftcc ptr @swift_getTypeByMangledNameInContext2(ptr %18, i64 %13, ptr null, ptr null) #47
  store atomic ptr %19, ptr %0 monotonic, align 8
  br label %9
}

; Function Attrs: nounwind memory(argmem: readwrite)
declare swiftcc ptr @swift_getTypeByMangledNameInContext2(ptr, i64, ptr, ptr) local_unnamed_addr #20

; Function Attrs: alwaysinline nounwind
define linkonce_odr hidden ptr @__swift_async_resume_get_context(ptr %0) #14 {
  ret ptr %0
}

; Function Attrs: alwaysinline nounwind
define internal swifttailcc void @"$s4null10ShapeTestsV5shapeyyYaKFTf4d_n.1"(ptr %0, i64 %1, i64 %2, ptr %3) #15 {
  musttail call swifttailcc void @swift_task_switch(ptr swiftasync %3, ptr %0, i64 %1, i64 %2) #5
  ret void
}

; Function Attrs: nounwind
declare swifttailcc void @swift_task_switch(ptr, ptr, i64, i64) local_unnamed_addr #5

; Function Attrs: noduplicate nomerge nounwind
declare { ptr } @llvm.coro.suspend.async.sl_p0s(i32, ptr, ptr, ...) #13

declare swiftcc void @"$sScS10makeStream2of15bufferingPolicyScSyxG6stream_ScS12ContinuationVyx_G12continuationtxm_AG09BufferingE0Oyx__GtFZ"(ptr noalias, ptr noalias, ptr, ptr noalias, ptr) local_unnamed_addr #1

; Function Attrs: mustprogress nounwind willreturn
declare ptr @swift_initStackObject(ptr, ptr) local_unnamed_addr #21

define internal swiftcc void @"$s4null10ShapeTestsV5shapeyyYaKFyyXEfU_TA"(ptr readonly swiftself captures(none) %0, ptr noalias readnone swifterror captures(none) dereferenceable(8) %1) #1 {
  %3 = getelementptr inbounds nuw i8, ptr %0, i64 16
  %4 = load ptr, ptr %3, align 8
  tail call swiftcc void @"$s4null10ShapeTestsV5shapeyyYaKFyyXEfU_"(ptr noalias %4, ptr swiftself undef, ptr noalias swifterror captures(none) dereferenceable(8) %1)
  ret void
}

; Function Attrs: alwaysinline nounwind
define internal swifttailcc void @"$s4null10ShapeTestsV5shapeyyYaKFTf4d_n.0"(ptr %0, ptr %1, ptr %2, ptr %3, ptr %4, ptr %5) #15 {
  musttail call swifttailcc void %0(ptr swiftasync %1, ptr %2, ptr %3, ptr %4, ptr %5) #5
  ret void
}

; Function Attrs: noduplicate nomerge nounwind
declare { ptr, ptr, ptr, i64, i64, ptr } @llvm.coro.suspend.async.sl_p0p0p0i64i64p0s(i32, ptr, ptr, ...) #13

; Function Attrs: alwaysinline nounwind
define internal swifttailcc void @"$s4null10ShapeTestsV5shapeyyYaKFTf4d_n.0.3"(ptr readonly captures(none) %0, ptr %1, ptr %2) #15 {
  musttail call swifttailcc void %0(ptr swiftasync %1, ptr swiftself %2) #5
  ret void
}

; Function Attrs: cold noreturn nounwind memory(inaccessiblemem: write)
declare void @llvm.trap() #22

; Function Attrs: mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare { i64, i1 } @llvm.sadd.with.overflow.i64(i64, i64) #23

; Function Attrs: mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare { i64, i1 } @llvm.usub.with.overflow.i64(i64, i64) #23

declare swiftcc void @"$s7Testing12__ExpressionV16__fromSyntaxNodeyACSSFZ"(ptr noalias sret(%swift.opaque), i64, ptr) local_unnamed_addr #1

define internal swiftcc ptr @"$s4null10ShapeTestsV5shapeyyYaKFSay7Testing7CommentVGyXEfu6_TA"(ptr readonly swiftself captures(none) %0) #1 {
  %2 = getelementptr inbounds nuw i8, ptr %0, i64 16
  %3 = load ptr, ptr %2, align 8
  %4 = getelementptr inbounds nuw i8, ptr %0, i64 24
  %5 = load ptr, ptr %4, align 8
  %6 = getelementptr inbounds nuw i8, ptr %0, i64 32
  %7 = load i64, ptr %6, align 8
  %8 = getelementptr inbounds nuw i8, ptr %0, i64 40
  %9 = load i64, ptr %8, align 8
  %10 = tail call swiftcc ptr @"$s4null10ShapeTestsV5shapeyyYaKFSay7Testing7CommentVGyXEfu6_"(ptr %3, ptr %5, i64 %7, i64 %9)
  ret ptr %10
}

declare swiftcc void @"$s7Testing14SourceLocationV6__here6fileID0E4Path4line6columnACSS_SSS2itFZ"(ptr noalias sret(%swift.opaque), i64, ptr, i64, ptr, i64, i64) local_unnamed_addr #1

declare swiftcc { i64, i8 } @"$s7Testing12__checkValue_10expression0D25WithCapturedRuntimeValues26mismatchedErrorDescription10difference0i13ExitConditionK08comments10isRequired14sourceLocations6ResultOyyts0J0_pGSb_AA12__ExpressionVAPSgyXKSSSgyXKARyXKARyXKSayAA7CommentVGyXKSbAA06SourceS0VtF"(i1, ptr noalias, ptr, ptr, ptr, ptr, ptr, ptr, ptr, ptr, ptr, ptr, i1, ptr noalias) local_unnamed_addr #1

; Function Attrs: noinline nounwind
define linkonce_odr hidden void @"$ss6ResultOyyts5Error_pGWOe"(i64 %0, i8 %1) local_unnamed_addr #24 {
  %3 = icmp eq i8 %1, 1
  br i1 %3, label %4, label %6

4:                                                ; preds = %2
  %5 = inttoptr i64 %0 to ptr
  tail call void @swift_errorRelease(ptr %5) #5
  br label %6

6:                                                ; preds = %4, %2
  ret void
}

; Function Attrs: nounwind
declare void @swift_errorRelease(ptr) local_unnamed_addr #5

; Function Attrs: nounwind optsize
declare void @os_unfair_lock_lock(ptr noundef) local_unnamed_addr #25

declare swiftcc void @"$sScT6cancelyyF"(ptr, ptr, ptr, ptr) local_unnamed_addr #1

; Function Attrs: mustprogress nounwind willreturn
declare ptr @swift_retain(ptr returned) local_unnamed_addr #21

; Function Attrs: nounwind optsize
declare void @os_unfair_lock_unlock(ptr noundef) local_unnamed_addr #25

; Function Attrs: mustprogress nofree noinline norecurse nosync nounwind willreturn memory(none)
define private fastcc void @__swift_fixLifetime(ptr readnone captures(none) %0) unnamed_addr #26 {
  ret void
}

; Function Attrs: nounwind
declare void @swift_unknownObjectRelease(ptr) local_unnamed_addr #5

; Function Attrs: alwaysinline nounwind
define internal swifttailcc void @"$s4null10ShapeTestsV5shapeyyYaKFTf4d_n.0.4"(ptr readonly captures(none) %0, ptr %1, ptr %2) #15 {
  musttail call swifttailcc void %0(ptr swiftasync %1, ptr swiftself %2) #5
  ret void
}

; Function Attrs: mustprogress nofree nounwind willreturn memory(read)
declare ptr @swift_getObjectType(ptr) local_unnamed_addr #27

declare swiftcc { i64, i64 } @"$sScA15unownedExecutorScevgTj"(ptr swiftself, ptr, ptr) local_unnamed_addr #1

declare swiftcc %swift.metadata_response @"$s7Testing7CommentV19StringInterpolationVMa"(i64) local_unnamed_addr #1

declare swiftcc %swift.metadata_response @"$s7Testing7CommentVMa"(i64) local_unnamed_addr #1

declare swiftcc void @"$s7Testing7CommentV19StringInterpolationV15literalCapacity18interpolationCountAESi_SitcfC"(ptr noalias sret(%swift.opaque), i64, i64) local_unnamed_addr #1

declare swiftcc { ptr, ptr } @"$s7Testing7CommentV19StringInterpolationV8rawValueSSvM"(ptr noalias dereferenceable(32), ptr swiftself) #1

; Function Attrs: nofree nosync nounwind memory(none)
declare ptr @llvm.coro.prepare.retcon(ptr) #28

declare swiftcc { i64, ptr } @"$sSS7TestingE17describingForTestSSx_tclufC"(ptr noalias, ptr) local_unnamed_addr #1

; Function Attrs: nounwind
declare ptr @swift_unknownObjectRetain(ptr returned) local_unnamed_addr #5

declare swiftcc void @"$s7Testing7CommentV19stringInterpolationA2C06StringD0V_tcfC"(ptr noalias sret(%swift.opaque), ptr noalias) local_unnamed_addr #1

; Function Attrs: alwaysinline nounwind
define internal swifttailcc void @"$s4null10ShapeTestsV5shapeyyYaKF7windowsL_2ofs10ArraySliceVyAA6WindowVGyyKXE_tYaKF.1"(ptr %0, i64 %1, i64 %2, ptr %3) #15 {
  musttail call swifttailcc void @swift_task_switch(ptr swiftasync %3, ptr %0, i64 %1, i64 %2) #5
  ret void
}

; Function Attrs: nounwind
declare ptr @swift_bridgeObjectRetain(ptr returned) local_unnamed_addr #5

; Function Attrs: alwaysinline nounwind
define internal swifttailcc void @"$s4null10ShapeTestsV5shapeyyYaKF7windowsL_2ofs10ArraySliceVyAA6WindowVGyyKXE_tYaKF.0"(ptr readonly captures(none) %0, ptr %1, ptr %2, ptr %3, i64 %4, i64 %5, ptr %6) #15 {
  musttail call swifttailcc void %0(ptr swiftasync %1, ptr %2, ptr %3, i64 %4, i64 %5, ptr swiftself %6) #5
  ret void
}

; Function Attrs: alwaysinline nounwind
define internal swifttailcc void @"$s4null10ShapeTestsV5shapeyyYaKF7windowsL_2ofs10ArraySliceVyAA6WindowVGyyKXE_tYaKF.0.5"(ptr readonly captures(none) %0, ptr %1, i64 %2, i64 %3, i64 %4, ptr %5) #15 {
  musttail call swifttailcc void %0(ptr swiftasync %1, i64 %2, i64 %3, i64 %4, ptr swiftself %5) #5
  ret void
}

; Function Attrs: noduplicate nomerge nounwind
declare { ptr, i1 } @llvm.coro.suspend.async.sl_p0i1s(i32, ptr, ptr, ...) #13

declare swiftcc void @"$ss5print_9separator10terminatoryypd_S2StF"(ptr, i64, ptr, i64, ptr) local_unnamed_addr #1

declare swiftcc i1 @"$ss042_stdlib_isOSVersionAtLeastOrVariantVersiondE0yBi1_Bw_BwBwBwBwBwtF"(i64, i64, i64, i64, i64, i64) local_unnamed_addr #1

; Function Attrs: nounwind
declare swiftcc { ptr, ptr } @swift_allocError(ptr, ptr, ptr, i1) local_unnamed_addr #5

declare swiftcc void @swift_willThrowTypedImpl(ptr noalias, ptr, ptr) local_unnamed_addr #1

; Function Attrs: alwaysinline nounwind
define internal swifttailcc void @"$s4null10ShapeTestsV5shapeyyYaKF7windowsL_2ofs10ArraySliceVyAA6WindowVGyyKXE_tYaKF.0.6"(ptr readonly captures(none) %0, ptr %1, ptr %2, ptr %3, i64 %4, i64 %5, ptr %6) #15 {
  musttail call swifttailcc void %0(ptr swiftasync %1, ptr %2, ptr %3, i64 %4, i64 %5, ptr swiftself %6) #5
  ret void
}

declare swiftcc void @"$ss11_StringGutsV4growyySiF"(i64, ptr swiftself captures(none) dereferenceable(16)) local_unnamed_addr #1

declare swiftcc %swift.metadata_response @"$ss15ContinuousClockVMa"(i64) local_unnamed_addr #1

declare swiftcc %swift.metadata_response @"$ss15ContinuousClockV7InstantVMa"(i64) local_unnamed_addr #1

; Function Attrs: alwaysinline nounwind
define internal swifttailcc void @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLC17waitForEventCount_6withinSbSi_s8DurationVtYaFAA6WindowV_Tg5.1"(ptr %0, i64 %1, i64 %2, ptr %3) #15 {
  musttail call swifttailcc void @swift_task_switch(ptr swiftasync %3, ptr %0, i64 %1, i64 %2) #5
  ret void
}

declare swiftcc void @"$ss15ContinuousClockV3nowAB7InstantVvgZ"(ptr noalias sret(%swift.opaque)) local_unnamed_addr #1

declare swiftcc void @"$ss15ContinuousClockV7InstantV8advanced2byADs8DurationV_tF"(ptr noalias sret(%swift.opaque), i64, i64, ptr noalias swiftself) local_unnamed_addr #1

declare swiftcc i1 @"$ss15ContinuousClockV7InstantV1loiySbAD_ADtFZ"(ptr noalias, ptr noalias) local_unnamed_addr #1

; Function Attrs: alwaysinline nounwind
define internal swifttailcc void @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLC17waitForEventCount_6withinSbSi_s8DurationVtYaFAA6WindowV_Tg5.0"(ptr readonly captures(none) %0, ptr %1, i1 %2) #15 {
  musttail call swifttailcc void %0(ptr swiftasync %1, i1 %2) #5
  ret void
}

declare swiftcc void @"$ss5ClockPss010ContinuousA0VRszrlE10continuousADvgZ"(ptr noalias sret(%swift.opaque)) local_unnamed_addr #1

declare swiftcc void @"$ss5ClockP3now7InstantQzvgTj"(ptr noalias sret(%swift.opaque), ptr noalias swiftself, ptr, ptr) local_unnamed_addr #1

; Function Attrs: nofree noinline nosync nounwind memory(none)
define linkonce_odr hidden ptr @"$ss15ContinuousClockVABs0B0sWl"() local_unnamed_addr #17 {
  %1 = load ptr, ptr @"$ss15ContinuousClockVABs0B0sWL", align 8
  %2 = icmp eq ptr %1, null
  br i1 %2, label %3, label %7

3:                                                ; preds = %0
  %4 = tail call swiftcc %swift.metadata_response @"$ss15ContinuousClockVMa"(i64 255) #40
  %5 = extractvalue %swift.metadata_response %4, 0
  %6 = tail call ptr @swift_getWitnessTable(ptr nonnull @"$ss15ContinuousClockVs0B0sMc", ptr %5, ptr undef) #41
  store atomic ptr %6, ptr @"$ss15ContinuousClockVABs0B0sWL" release, align 8
  br label %7

7:                                                ; preds = %3, %0
  %8 = phi ptr [ %1, %0 ], [ %6, %3 ]
  ret ptr %8
}

; Function Attrs: nofree nounwind memory(read)
declare ptr @swift_getWitnessTable(ptr, ptr, ptr) local_unnamed_addr #29

declare swiftcc void @"$ss15InstantProtocolP8advanced2byx8DurationQz_tFTj"(ptr noalias sret(%swift.opaque), ptr noalias, ptr noalias swiftself, ptr, ptr) local_unnamed_addr #1

; Function Attrs: nofree noinline nosync nounwind memory(none)
define linkonce_odr hidden ptr @"$ss15ContinuousClockV7InstantVADs0C8ProtocolsWl"() local_unnamed_addr #17 {
  %1 = load ptr, ptr @"$ss15ContinuousClockV7InstantVADs0C8ProtocolsWL", align 8
  %2 = icmp eq ptr %1, null
  br i1 %2, label %3, label %7

3:                                                ; preds = %0
  %4 = tail call swiftcc %swift.metadata_response @"$ss15ContinuousClockV7InstantVMa"(i64 255) #40
  %5 = extractvalue %swift.metadata_response %4, 0
  %6 = tail call ptr @swift_getWitnessTable(ptr nonnull @"$ss15ContinuousClockV7InstantVs0C8ProtocolsMc", ptr %5, ptr undef) #41
  store atomic ptr %6, ptr @"$ss15ContinuousClockV7InstantVADs0C8ProtocolsWL" release, align 8
  br label %7

7:                                                ; preds = %3, %0
  %8 = phi ptr [ %1, %0 ], [ %6, %3 ]
  ret ptr %8
}

declare swifttailcc void @"$ss5ClockP5sleep5until9tolerancey7InstantQz_8DurationQzSgtYaKFTj"(ptr swiftasync, ptr noalias, ptr noalias, ptr noalias swiftself, ptr, ptr) #1

; Function Attrs: alwaysinline nounwind
define internal swifttailcc void @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLC17waitForEventCount_6withinSbSi_s8DurationVtYaFAA6WindowV_Tg5.0.7"(ptr readonly captures(none) %0, ptr %1, ptr %2, ptr %3, ptr %4, ptr %5, ptr %6) #15 {
  musttail call swifttailcc void %0(ptr swiftasync %1, ptr noalias %2, ptr noalias %3, ptr noalias swiftself %4, ptr %5, ptr %6) #5
  ret void
}

declare swiftcc void @"$sScS12ContinuationV5yieldyAB11YieldResultOyx__GxnF"(ptr noalias sret(%swift.opaque), ptr noalias, ptr, ptr noalias swiftself) local_unnamed_addr #1

declare swiftcc %swift.metadata_response @"$sScPMa"(i64) local_unnamed_addr #1

define internal swiftcc void @__swift_closure_destructor(ptr swiftself %0) #1 {
  %2 = tail call ptr @__swift_instantiateConcreteTypeFromMangledNameV2(ptr nonnull @"$sScSy4null6WindowVGMd", ptr nonnull @"$sScSy4null6WindowVGMR") #41
  %3 = getelementptr inbounds i8, ptr %2, i64 -8
  %4 = load ptr, ptr %3, align 8, !invariant.load !41, !dereferenceable !42
  %5 = getelementptr inbounds nuw i8, ptr %4, i64 80
  %6 = load i32, ptr %5, align 8, !invariant.load !41
  %7 = and i32 %6, 255
  %8 = zext nneg i32 %7 to i64
  %9 = xor i64 %8, -1
  %10 = add nuw nsw i64 %8, 32
  %11 = and i64 %10, %9
  %12 = getelementptr inbounds nuw i8, ptr %4, i64 64
  %13 = load i64, ptr %12, align 8, !invariant.load !41
  %14 = or i64 %8, 7
  %15 = add i64 %13, 7
  %16 = add i64 %15, %11
  %17 = and i64 %16, -8
  %18 = add i64 %17, 8
  %19 = getelementptr inbounds nuw i8, ptr %0, i64 16
  %20 = load ptr, ptr %19, align 8
  tail call void @swift_unknownObjectRelease(ptr %20) #5
  %21 = getelementptr inbounds nuw i8, ptr %0, i64 %11
  %22 = getelementptr inbounds nuw i8, ptr %4, i64 8
  %23 = load ptr, ptr %22, align 8, !invariant.load !41
  tail call void %23(ptr noalias %21, ptr %2) #5
  %24 = getelementptr inbounds i8, ptr %0, i64 %17
  %25 = load ptr, ptr %24, align 8
  tail call void @swift_release(ptr %25) #5
  tail call void @swift_deallocObject(ptr %0, i64 %18, i64 %14) #5
  ret void
}

; Function Attrs: nounwind
declare void @swift_deallocObject(ptr, i64, i64) local_unnamed_addr #5

; Function Attrs: nounwind
define internal swifttailcc void @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLC6streamADyxGScSyxG_tcfcyyYacfU_AA6WindowV_Tg5TA"(ptr noalias readnone captures(none) %0, ptr swiftasync initializes((16, 24)) %1, ptr swiftself %2) #2 {
  %4 = getelementptr inbounds nuw i8, ptr %1, i64 16
  %5 = tail call token @llvm.coro.id.async(i32 16, i32 16, i32 1, ptr nonnull @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLC6streamADyxGScSyxG_tcfcyyYacfU_AA6WindowV_Tg5TATu")
  %6 = tail call noalias nonnull ptr @llvm.coro.begin(token %5, ptr null)
  %7 = tail call ptr @__swift_instantiateConcreteTypeFromMangledNameV2(ptr nonnull @"$sScSy4null6WindowVGMd", ptr nonnull @"$sScSy4null6WindowVGMR") #41
  %8 = getelementptr inbounds i8, ptr %7, i64 -8
  %9 = load ptr, ptr %8, align 8, !invariant.load !41, !dereferenceable !42
  %10 = getelementptr inbounds nuw i8, ptr %9, i64 80
  %11 = load i32, ptr %10, align 8, !invariant.load !41
  %12 = and i32 %11, 255
  %13 = zext nneg i32 %12 to i64
  %14 = xor i64 %13, -1
  %15 = add nuw nsw i64 %13, 32
  %16 = and i64 %15, %14
  %17 = getelementptr inbounds nuw i8, ptr %9, i64 64
  %18 = load i64, ptr %17, align 8, !invariant.load !41
  %19 = add i64 %18, 7
  %20 = add i64 %19, %16
  %21 = and i64 %20, -8
  %22 = getelementptr inbounds nuw i8, ptr %2, i64 16
  %23 = load i64, ptr %22, align 8
  %24 = getelementptr inbounds nuw i8, ptr %2, i64 24
  %25 = load i64, ptr %24, align 8
  %26 = getelementptr inbounds nuw i8, ptr %2, i64 %16
  %27 = getelementptr inbounds i8, ptr %2, i64 %21
  %28 = load ptr, ptr %27, align 8
  %29 = load i32, ptr getelementptr inbounds nuw (i8, ptr @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLC6streamADyxGScSyxG_tcfcyyYacfU_AA6WindowV_Tg5Tu", i64 4), align 4
  %30 = zext i32 %29 to i64
  %31 = tail call swiftcc ptr @swift_task_alloc(i64 %30) #12
  store ptr %31, ptr %4, align 8
  tail call void @llvm.lifetime.start.p0(i64 -1, ptr %31)
  store ptr %1, ptr %31, align 8
  %32 = getelementptr inbounds nuw i8, ptr %31, i64 8
  store ptr @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLC6streamADyxGScSyxG_tcfcyyYacfU_AA6WindowV_Tg5TATQ0_", ptr %32, align 8
  musttail call swifttailcc void @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLC6streamADyxGScSyxG_tcfcyyYacfU_AA6WindowV_Tg5"(ptr noalias captures(none) %0, ptr nonnull swiftasync %31, i64 %23, i64 %25, ptr noalias %26, ptr %28) #5
  ret void
}

define internal swifttailcc void @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLC6streamADyxGScSyxG_tcfcyyYacfU_AA6WindowV_Tg5TATQ0_"(ptr readonly swiftasync captures(none) %0) #1 {
  %2 = load ptr, ptr %0, align 8
  %3 = tail call ptr @llvm.swift.async.context.addr()
  store ptr %2, ptr %3, align 8
  %4 = getelementptr inbounds nuw i8, ptr %2, i64 16
  %5 = load ptr, ptr %4, align 8
  %6 = load ptr, ptr %0, align 8
  tail call swiftcc void @swift_task_dealloc(ptr nonnull %5) #12
  tail call void @llvm.lifetime.end.p0(i64 -1, ptr nonnull %5)
  %7 = getelementptr inbounds nuw i8, ptr %6, i64 8
  %8 = load ptr, ptr %7, align 8
  musttail call swifttailcc void %8(ptr swiftasync %6) #5
  ret void
}

; Function Attrs: alwaysinline nounwind
define internal swifttailcc void @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLC6streamADyxGScSyxG_tcfcyyYacfU_AA6WindowV_Tg5TA.0"(ptr readonly captures(none) %0, ptr captures(none) %1, ptr %2, i64 %3, i64 %4, ptr %5, ptr %6) #15 {
  musttail call swifttailcc void %0(ptr noalias captures(none) %1, ptr swiftasync %2, i64 %3, i64 %4, ptr noalias %5, ptr %6) #5
  ret void
}

; Function Attrs: alwaysinline nounwind
define internal swifttailcc void @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLC6streamADyxGScSyxG_tcfcyyYacfU_AA6WindowV_Tg5TA.0.8"(ptr readonly captures(none) %0, ptr %1) #15 {
  musttail call swifttailcc void %0(ptr swiftasync %1) #5
  ret void
}

; Function Attrs: nounwind
define internal swiftcc void @__swift_closure_destructor.10(ptr swiftself %0) #2 {
  %2 = getelementptr inbounds nuw i8, ptr %0, i64 24
  %3 = load ptr, ptr %2, align 8
  tail call void @swift_release(ptr %3) #5
  tail call void @swift_deallocObject(ptr %0, i64 32, i64 7) #5
  ret void
}

define internal swifttailcc void @"$sxIeAgHr_xs5Error_pIegHrzo_s8SendableRzs5NeverORs_r0_lTRyt_Tg5TA"(ptr noalias captures(none) %0, ptr swiftasync initializes((16, 24)) %1, ptr readonly swiftself captures(none) %2) #1 {
  %4 = getelementptr inbounds nuw i8, ptr %1, i64 16
  %5 = tail call token @llvm.coro.id.async(i32 16, i32 16, i32 1, ptr nonnull @"$sxIeAgHr_xs5Error_pIegHrzo_s8SendableRzs5NeverORs_r0_lTRyt_Tg5TATu")
  %6 = tail call noalias nonnull ptr @llvm.coro.begin(token %5, ptr null)
  %7 = getelementptr inbounds nuw i8, ptr %2, i64 16
  %8 = load ptr, ptr %7, align 8
  %9 = getelementptr inbounds nuw i8, ptr %2, i64 24
  %10 = load ptr, ptr %9, align 8
  %11 = load i32, ptr getelementptr inbounds nuw (i8, ptr @"$sxIeAgHr_xs5Error_pIegHrzo_s8SendableRzs5NeverORs_r0_lTRyt_Tg5Tu", i64 4), align 4
  %12 = zext i32 %11 to i64
  %13 = tail call swiftcc ptr @swift_task_alloc(i64 %12) #12
  store ptr %13, ptr %4, align 8
  tail call void @llvm.lifetime.start.p0(i64 -1, ptr %13)
  store ptr %1, ptr %13, align 8
  %14 = getelementptr inbounds nuw i8, ptr %13, i64 8
  store ptr @"$sxIeAgHr_xs5Error_pIegHrzo_s8SendableRzs5NeverORs_r0_lTRyt_Tg5TATQ0_", ptr %14, align 8
  %15 = load i32, ptr @"$sxIeAgHr_xs5Error_pIegHrzo_s8SendableRzs5NeverORs_r0_lTRyt_Tg5Tu", align 8
  %16 = sext i32 %15 to i64
  %17 = add i64 %16, ptrtoint (ptr @"$sxIeAgHr_xs5Error_pIegHrzo_s8SendableRzs5NeverORs_r0_lTRyt_Tg5Tu" to i64)
  %18 = inttoptr i64 %17 to ptr
  musttail call swifttailcc void %18(ptr noalias captures(none) %0, ptr nonnull swiftasync %13, ptr %8, ptr %10) #5
  ret void
}

define internal swifttailcc void @"$sxIeAgHr_xs5Error_pIegHrzo_s8SendableRzs5NeverORs_r0_lTRyt_Tg5TATQ0_"(ptr readonly swiftasync captures(none) %0, ptr swiftself %1) #1 {
  %3 = load ptr, ptr %0, align 8
  %4 = tail call ptr @llvm.swift.async.context.addr()
  store ptr %3, ptr %4, align 8
  %5 = getelementptr inbounds nuw i8, ptr %3, i64 16
  %6 = load ptr, ptr %5, align 8
  %7 = load ptr, ptr %0, align 8
  tail call swiftcc void @swift_task_dealloc(ptr nonnull %6) #12
  tail call void @llvm.lifetime.end.p0(i64 -1, ptr nonnull %6)
  %8 = getelementptr inbounds nuw i8, ptr %7, i64 8
  %9 = load ptr, ptr %8, align 8
  musttail call swifttailcc void %9(ptr swiftasync %7, ptr swiftself %1) #5
  ret void
}

; Function Attrs: alwaysinline nounwind
define internal swifttailcc void @"$sxIeAgHr_xs5Error_pIegHrzo_s8SendableRzs5NeverORs_r0_lTRyt_Tg5TA.0"(ptr readonly captures(none) %0, ptr captures(none) %1, ptr %2, ptr %3, ptr %4) #15 {
  musttail call swifttailcc void %0(ptr noalias captures(none) %1, ptr swiftasync %2, ptr %3, ptr %4) #5
  ret void
}

; Function Attrs: alwaysinline nounwind
define internal swifttailcc void @"$sxIeAgHr_xs5Error_pIegHrzo_s8SendableRzs5NeverORs_r0_lTRyt_Tg5TA.0.12"(ptr readonly captures(none) %0, ptr %1, ptr %2) #15 {
  musttail call swifttailcc void %0(ptr swiftasync %1, ptr swiftself %2) #5
  ret void
}

; Function Attrs: nofree nounwind memory(read)
declare swiftcc %swift.async_task_and_context @swift_task_create(i64, ptr, ptr, ptr, ptr) local_unnamed_addr #29

; Function Attrs: noinline nounwind
define linkonce_odr hidden ptr @"$sScPSgWOh"(ptr %0) local_unnamed_addr #24 {
  %2 = tail call ptr @__swift_instantiateConcreteTypeFromMangledNameV2(ptr nonnull @"$sScPSgMd", ptr nonnull @"$sScPSgMR") #41
  %3 = getelementptr inbounds i8, ptr %2, i64 -8
  %4 = load ptr, ptr %3, align 8, !invariant.load !41, !dereferenceable !42
  %5 = getelementptr inbounds nuw i8, ptr %4, i64 8
  %6 = load ptr, ptr %5, align 8, !invariant.load !41
  tail call void %6(ptr noalias %0, ptr %2) #5
  ret ptr %0
}

declare swiftcc i8 @"$sScP8rawValues5UInt8Vvg"(ptr noalias swiftself) local_unnamed_addr #1

; Function Attrs: alwaysinline nounwind
define internal swifttailcc void @"$sxIeAgHr_xs5Error_pIegHrzo_s8SendableRzs5NeverORs_r0_lTRyt_Tg5.0"(ptr readonly captures(none) %0, ptr captures(none) %1, ptr %2, ptr %3) #15 {
  musttail call swifttailcc void %0(ptr noalias captures(none) %1, ptr swiftasync %2, ptr swiftself %3) #5
  ret void
}

; Function Attrs: alwaysinline nounwind
define internal swifttailcc void @"$sxIeAgHr_xs5Error_pIegHrzo_s8SendableRzs5NeverORs_r0_lTRyt_Tg5.0.13"(ptr readonly captures(none) %0, ptr %1, ptr %2) #15 {
  musttail call swifttailcc void %0(ptr swiftasync %1, ptr swiftself %2) #5
  ret void
}

; Function Attrs: alwaysinline nounwind
define internal swifttailcc void @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLC6streamADyxGScSyxG_tcfcyyYacfU_AA6WindowV_Tg5.1"(ptr %0, i64 %1, i64 %2, ptr %3) #15 {
  musttail call swifttailcc void @swift_task_switch(ptr swiftasync %3, ptr %0, i64 %1, i64 %2) #5
  ret void
}

declare swiftcc void @"$sScS17makeAsyncIteratorScS0C0Vyx_GyF"(ptr noalias sret(%swift.opaque), ptr, ptr noalias swiftself) local_unnamed_addr #1

declare swifttailcc void @"$sScS8IteratorV4next9isolationxSgScA_pSgYi_tYaF"(ptr noalias, ptr swiftasync, i64, i64, ptr, ptr swiftself) #1

; Function Attrs: alwaysinline nounwind
define internal swifttailcc void @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLC6streamADyxGScSyxG_tcfcyyYacfU_AA6WindowV_Tg5.0"(ptr readonly captures(none) %0, ptr %1, ptr %2, i64 %3, i64 %4, ptr %5, ptr %6) #15 {
  musttail call swifttailcc void %0(ptr noalias %1, ptr swiftasync %2, i64 %3, i64 %4, ptr %5, ptr swiftself %6) #5
  ret void
}

; Function Attrs: alwaysinline nounwind
define internal swifttailcc void @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLC6streamADyxGScSyxG_tcfcyyYacfU_AA6WindowV_Tg5.0.14"(ptr readonly captures(none) %0, ptr %1) #15 {
  musttail call swifttailcc void %0(ptr swiftasync %1) #5
  ret void
}

define internal swiftcc void @"$s4null5Probe33_33B5CAB58C018CD4C6535CC4D1011521LLC6streamADyxGScSyxG_tcfcyyYacfU_ySayxGzYbXEfU_AA6WindowV_TG5TA"(ptr noalias readnone sret(%swift.opaque) captures(none) %0, ptr nonnull captures(none) dereferenceable(8) %1, ptr nonnull readonly swiftself captures(none) %2, ptr noalias nonnull swifterror captures(none) dereferenceable(8) %3) unnamed_addr #1 {
  unreachable
}

; Function Attrs: mustprogress nounwind willreturn
declare zeroext i1 @swift_isUniquelyReferenced_nonNull_native(ptr) local_unnamed_addr #21

; Function Attrs: inlinehint mustprogress nofree norecurse nosync nounwind optsize ssp willreturn memory(none) uwtable(sync)
define internal fastcc zeroext i1 @_swift_stdlib_has_malloc_size() unnamed_addr #30 {
  unreachable
}

; Function Attrs: mustprogress nocallback nofree nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #31

; Function Attrs: mustprogress nocallback nofree nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memmove.p0.p0.i64(ptr writeonly captures(none), ptr readonly captures(none), i64, i1 immarg) #31

; Function Attrs: inlinehint optsize ssp uwtable(sync)
define internal fastcc i64 @_swift_stdlib_malloc_size(ptr noundef %0) unnamed_addr #32 {
  unreachable
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare { i64, i1 } @llvm.smul.with.overflow.i64(i64, i64) #23

declare swiftcc i1 @"$s7Testing4TestV7__store_4into8asTypeAtSbACyYaYbc_SvSVtFZ"(ptr, ptr, ptr, ptr) local_unnamed_addr #1

; Function Attrs: alwaysinline nounwind
define internal swifttailcc void @"$s4null10ShapeTestsV09$s4null10bC55V5shape4TestfMp_33testContentRecord51037c1b14198448fMu_33_33B5CAB58C018CD4C6535CC4D1011521LLs6UInt32V4kind_AG9reserved1SbSv_S2VSgSutXC8accessorSu7contextSu9reserved2tvpZfiSbSv_SVAJSutcfU_7Testing4TestVyYaYbcfu_.0"(ptr %0, ptr %1, ptr %2) #15 {
  musttail call swifttailcc void %0(ptr noalias %1, ptr swiftasync %2) #5
  ret void
}

; Function Attrs: alwaysinline nounwind
define internal swifttailcc void @"$s4null10ShapeTestsV09$s4null10bC55V5shape4TestfMp_33testContentRecord51037c1b14198448fMu_33_33B5CAB58C018CD4C6535CC4D1011521LLs6UInt32V4kind_AG9reserved1SbSv_S2VSgSutXC8accessorSu7contextSu9reserved2tvpZfiSbSv_SVAJSutcfU_7Testing4TestVyYaYbcfu_.0.15"(ptr %0, ptr %1) #15 {
  musttail call swifttailcc void %0(ptr swiftasync %1) #5
  ret void
}

declare swiftcc %swift.metadata_response @"$s7Testing14__SourceBoundsVMa"(i64) local_unnamed_addr #1

; Function Attrs: alwaysinline nounwind
define internal swifttailcc void @"$s4null10ShapeTestsV09$s4null10bC47V5shape4TestfMp_25generator51037c1b14198448fMu_33_33B5CAB58C018CD4C6535CC4D1011521LL7Testing4TestVyYaYbFZ.1"(ptr %0, i64 %1, i64 %2, ptr %3) #15 {
  musttail call swifttailcc void @swift_task_switch(ptr swiftasync %3, ptr %0, i64 %1, i64 %2) #5
  ret void
}

declare swiftcc void @"$s7Testing14SourceLocationV17__uncheckedFileID8filePath4line6columnACSS_SSS2itcfC"(ptr noalias sret(%swift.opaque), i64, ptr, i64, ptr, i64, i64) local_unnamed_addr #1

declare swiftcc void @"$s7Testing14__SourceBoundsV21__uncheckedLowerBound05upperF0AcA0B8LocationV_Si4line_Si6columnttcfC"(ptr noalias sret(%swift.opaque), ptr noalias, i64, i64) local_unnamed_addr #1

declare swiftcc void @"$s7Testing4TestV10__function5named2in02xcB18CompatibleSelector11displayName6traits12sourceBounds10parameters12testFunctionACSS_xmSg10ObjectiveC0H0VSgSSSgSayAA0B5Trait_pGAA08__SourceM0VSaySS05firstJ0_AR06secondJ0ypXp4typetGyyYaYbKctRi_zRi0_zlFZ"(ptr noalias sret(%swift.opaque), i64, ptr, i64, i64, i64, i64, ptr, ptr noalias, ptr, ptr, ptr, ptr) local_unnamed_addr #1

; Function Attrs: alwaysinline nounwind
define internal swifttailcc void @"$s4null10ShapeTestsV09$s4null10bC47V5shape4TestfMp_25generator51037c1b14198448fMu_33_33B5CAB58C018CD4C6535CC4D1011521LL7Testing4TestVyYaYbFZ.0"(ptr %0, ptr %1) #15 {
  musttail call swifttailcc void %0(ptr swiftasync %1) #5
  ret void
}

; Function Attrs: alwaysinline nounwind
define internal swifttailcc void @"$s4null10ShapeTestsV09$s4null10bC47V5shape4TestfMp_25generator51037c1b14198448fMu_33_33B5CAB58C018CD4C6535CC4D1011521LL7Testing4TestVyYaYbFZyyYaYbKcfu_Tf4d_n.0"(ptr %0, ptr %1) #15 {
  musttail call swifttailcc void %0(ptr swiftasync %1) #5
  ret void
}

; Function Attrs: alwaysinline nounwind
define internal swifttailcc void @"$s4null10ShapeTestsV09$s4null10bC47V5shape4TestfMp_25generator51037c1b14198448fMu_33_33B5CAB58C018CD4C6535CC4D1011521LL7Testing4TestVyYaYbFZyyYaYbKcfu_Tf4d_n.0.16"(ptr %0, ptr %1, ptr %2) #15 {
  musttail call swifttailcc void %0(ptr swiftasync %1, ptr swiftself %2) #5
  ret void
}

; Function Attrs: alwaysinline nounwind
define internal swifttailcc void @"$s4null10ShapeTestsV09$s4null10bC47V5shape4TestfMp_25generator51037c1b14198448fMu_33_33B5CAB58C018CD4C6535CC4D1011521LL7Testing4TestVyYaYbFZyyYaYbKcfu_Tf4d_n.0.17"(ptr %0, ptr %1, ptr %2) #15 {
  musttail call swifttailcc void %0(ptr swiftasync %1, ptr swiftself %2) #5
  ret void
}

declare swiftcc %swift.metadata_response @"$s7Testing14TimeLimitTraitV8DurationVMa"(i64) local_unnamed_addr #1

; Function Attrs: alwaysinline nounwind
define internal swifttailcc void @"$s4null43$s4null10ShapeTests5SuitefMp_9generatorfMu_33_33B5CAB58C018CD4C6535CC4D1011521LL7Testing4TestVyYaYbF.1"(ptr %0, i64 %1, i64 %2, ptr %3) #15 {
  musttail call swifttailcc void @swift_task_switch(ptr swiftasync %3, ptr %0, i64 %1, i64 %2) #5
  ret void
}

declare swiftcc void @"$s7Testing14TimeLimitTraitV8DurationV7minutesyAExSzRzlFZ"(ptr noalias sret(%swift.opaque), ptr noalias, ptr, ptr) local_unnamed_addr #1

; Function Attrs: noinline nounwind memory(none)
define linkonce_odr hidden ptr @"$sS2iSzsWl"() local_unnamed_addr #18 {
  %1 = load ptr, ptr @"$sS2iSzsWL", align 8
  %2 = icmp eq ptr %1, null
  br i1 %2, label %3, label %5

3:                                                ; preds = %0
  %4 = call ptr @swift_getWitnessTable(ptr nonnull @"$sSiSzsMc", ptr nonnull @"$sSiN", ptr undef) #41
  store atomic ptr %4, ptr @"$sS2iSzsWL" release, align 8
  br label %5

5:                                                ; preds = %3, %0
  %6 = phi ptr [ %1, %0 ], [ %4, %3 ]
  ret ptr %6
}

declare swiftcc void @"$s7Testing5TraitPA2A09TimeLimitB0VRszrlE04timeD0yA2E8DurationVFZ"(ptr noalias sret(%swift.opaque), ptr noalias) local_unnamed_addr #1

declare swiftcc %swift.metadata_response @"$s7Testing14TimeLimitTraitVMa"(i64) local_unnamed_addr #1

; Function Attrs: noinline nounwind
define linkonce_odr hidden ptr @__swift_allocate_boxed_opaque_existential_1(ptr %0) local_unnamed_addr #24 {
  %2 = getelementptr inbounds nuw i8, ptr %0, i64 24
  %3 = load ptr, ptr %2, align 8
  %4 = getelementptr inbounds i8, ptr %3, i64 -8
  %5 = load ptr, ptr %4, align 8, !invariant.load !41, !dereferenceable !42
  %6 = getelementptr inbounds nuw i8, ptr %5, i64 80
  %7 = load i32, ptr %6, align 8, !invariant.load !41
  %8 = and i32 %7, 131072
  %9 = icmp eq i32 %8, 0
  br i1 %9, label %10, label %12

10:                                               ; preds = %1, %12
  %11 = phi ptr [ %15, %12 ], [ %0, %1 ]
  ret ptr %11

12:                                               ; preds = %1
  %13 = call swiftcc { ptr, ptr } @swift_allocBox(ptr %3) #5
  %14 = extractvalue { ptr, ptr } %13, 0
  %15 = extractvalue { ptr, ptr } %13, 1
  store ptr %14, ptr %0, align 8
  br label %10
}

; Function Attrs: nounwind
declare swiftcc { ptr, ptr } @swift_allocBox(ptr) local_unnamed_addr #5

declare swiftcc void @"$s7Testing4TestV6__type_11displayName6traits12sourceBoundsACxm_SSSgSayAA10SuiteTrait_pGAA08__SourceH0VtRi_zRi0_zlFZ"(ptr noalias sret(%swift.opaque), ptr, i64, i64, ptr, ptr noalias, ptr) local_unnamed_addr #1

; Function Attrs: alwaysinline nounwind
define internal swifttailcc void @"$s4null43$s4null10ShapeTests5SuitefMp_9generatorfMu_33_33B5CAB58C018CD4C6535CC4D1011521LL7Testing4TestVyYaYbF.0"(ptr %0, ptr %1) #15 {
  musttail call swifttailcc void %0(ptr swiftasync %1) #5
  ret void
}

; Function Attrs: noinline nounwind willreturn memory(read)
define linkonce_odr hidden swiftcc %swift.metadata_response @__swift_instantiateGenericMetadata(i64 %0, ptr %1, ptr %2, ptr %3, ptr %4) local_unnamed_addr #33 {
  %6 = alloca [3 x ptr], align 8
  call void @llvm.lifetime.start.p0(i64 24, ptr nonnull %6)
  store ptr %1, ptr %6, align 8
  %7 = getelementptr inbounds nuw i8, ptr %6, i64 8
  store ptr %2, ptr %7, align 8
  %8 = getelementptr inbounds nuw i8, ptr %6, i64 16
  store ptr %3, ptr %8, align 8
  %9 = call swiftcc %swift.metadata_response @swift_getGenericMetadata(i64 %0, ptr nonnull %6, ptr %4) #41
  ret %swift.metadata_response %9
}

; Function Attrs: nofree nounwind memory(read)
declare swiftcc %swift.metadata_response @swift_getGenericMetadata(i64, ptr, ptr) local_unnamed_addr #29

; Function Attrs: nounwind
define linkonce_odr hidden ptr @__swift_memcpy4_4(ptr %0, ptr %1, ptr %2) #2 {
  %4 = load i32, ptr %1, align 4
  store i32 %4, ptr %0, align 4
  ret ptr %0
}

; Function Attrs: nounwind
define linkonce_odr hidden void @__swift_noop_void_return(ptr %0, ptr %1) #2 {
  ret void
}

; Function Attrs: nofree nounwind memory(read)
define linkonce_odr hidden i32 @"$sSo16os_unfair_lock_sVwet"(ptr noalias %0, i32 %1, ptr %2) #34 {
  %4 = icmp eq i32 %1, 0
  br i1 %4, label %12, label %5

5:                                                ; preds = %3
  %6 = getelementptr inbounds nuw i8, ptr %0, i64 4
  %7 = load i8, ptr %6, align 1
  %8 = icmp eq i8 %7, 0
  br i1 %8, label %12, label %9

9:                                                ; preds = %5
  %10 = load i32, ptr %0, align 1
  %11 = add i32 %10, 1
  br label %12

12:                                               ; preds = %3, %5, %9
  %13 = phi i32 [ %11, %9 ], [ 0, %5 ], [ 0, %3 ]
  ret i32 %13
}

; Function Attrs: nounwind
define linkonce_odr hidden void @"$sSo16os_unfair_lock_sVwst"(ptr noalias %0, i32 %1, i32 %2, ptr %3) #2 {
  %5 = getelementptr inbounds nuw i8, ptr %0, i64 4
  %6 = icmp eq i32 %2, 0
  %7 = icmp eq i32 %1, 0
  br i1 %7, label %8, label %9

8:                                                ; preds = %4
  br i1 %6, label %13, label %11

9:                                                ; preds = %4
  %10 = add i32 %1, -1
  store i32 %10, ptr %0, align 4
  br i1 %6, label %13, label %11

11:                                               ; preds = %9, %8
  %12 = phi i8 [ 0, %8 ], [ 1, %9 ]
  store i8 %12, ptr %5, align 4
  br label %13

13:                                               ; preds = %11, %9, %8
  ret void
}

; Function Attrs: nofree noinline nosync nounwind memory(none)
define linkonce_odr hidden swiftcc %swift.metadata_response @"$sSo16os_unfair_lock_sVMa"(i64 %0) #17 {
  %2 = load ptr, ptr @"$sSo16os_unfair_lock_sVML", align 8
  %3 = icmp eq ptr %2, null
  br i1 %3, label %4, label %10

4:                                                ; preds = %1
  %5 = tail call swiftcc %swift.metadata_response @swift_getForeignTypeMetadata(i64 %0, ptr nonnull getelementptr inbounds nuw (i8, ptr @"$sSo16os_unfair_lock_sVMf", i64 16)) #40
  %6 = extractvalue %swift.metadata_response %5, 0
  %7 = extractvalue %swift.metadata_response %5, 1
  %8 = icmp eq i64 %7, 0
  br i1 %8, label %9, label %10

9:                                                ; preds = %4
  store atomic ptr %6, ptr @"$sSo16os_unfair_lock_sVML" release, align 8
  br label %10

10:                                               ; preds = %9, %4, %1
  %11 = phi ptr [ %2, %1 ], [ %6, %9 ], [ %6, %4 ]
  %12 = phi i64 [ 0, %1 ], [ 0, %9 ], [ %7, %4 ]
  %13 = insertvalue %swift.metadata_response undef, ptr %11, 0
  %14 = insertvalue %swift.metadata_response %13, i64 %12, 1
  ret %swift.metadata_response %14
}

; Function Attrs: nofree nosync nounwind memory(none)
declare swiftcc %swift.metadata_response @swift_getForeignTypeMetadata(i64, ptr) local_unnamed_addr #28

; Function Attrs: optsize
declare i64 @malloc_size(ptr noundef) local_unnamed_addr #35

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.smin.i64(i64, i64) #36

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.smax.i64(i64, i64) #36

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: readwrite)
declare void @llvm.experimental.noalias.scope.decl(metadata) #37

; Function Attrs: nocallback nofree nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #38

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.umin.i64(i64, i64) #36

attributes #0 = { mustprogress nofree norecurse nosync nounwind willreturn memory(none) "frame-pointer"="non-leaf" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m1" "target-features"="+aes,+altnzcv,+bti,+ccdp,+ccidx,+ccpp,+complxnum,+crc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fptoint,+fullfp16,+jsconv,+lse,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+specrestrict,+ssbs,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8a" }
attributes #1 = { "frame-pointer"="non-leaf" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m1" "target-features"="+aes,+altnzcv,+bti,+ccdp,+ccidx,+ccpp,+complxnum,+crc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fptoint,+fullfp16,+jsconv,+lse,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+specrestrict,+ssbs,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8a" }
attributes #2 = { nounwind "frame-pointer"="non-leaf" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m1" "target-features"="+aes,+altnzcv,+bti,+ccdp,+ccidx,+ccpp,+complxnum,+crc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fptoint,+fullfp16,+jsconv,+lse,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+specrestrict,+ssbs,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8a" }
attributes #3 = { noinline presplitcoroutine "async_entry" "frame-pointer"="non-leaf" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m1" "target-features"="+aes,+altnzcv,+bti,+ccdp,+ccidx,+ccpp,+complxnum,+crc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fptoint,+fullfp16,+jsconv,+lse,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+specrestrict,+ssbs,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8a" }
attributes #4 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #5 = { nounwind }
attributes #6 = { noinline nounwind "async_entry" "frame-pointer"="non-leaf" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m1" "target-features"="+aes,+altnzcv,+bti,+ccdp,+ccidx,+ccpp,+complxnum,+crc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fptoint,+fullfp16,+jsconv,+lse,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+specrestrict,+ssbs,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8a" }
attributes #7 = { noinline "async_continuation" "frame-pointer"="non-leaf" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m1" "target-features"="+aes,+altnzcv,+bti,+ccdp,+ccidx,+ccpp,+complxnum,+crc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fptoint,+fullfp16,+jsconv,+lse,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+specrestrict,+ssbs,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8a" }
attributes #8 = { noinline "async_ret" "frame-pointer"="non-leaf" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m1" "target-features"="+aes,+altnzcv,+bti,+ccdp,+ccidx,+ccpp,+complxnum,+crc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fptoint,+fullfp16,+jsconv,+lse,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+specrestrict,+ssbs,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8a" }
attributes #9 = { noinline nounwind "async_ret" "frame-pointer"="non-leaf" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m1" "target-features"="+aes,+altnzcv,+bti,+ccdp,+ccidx,+ccpp,+complxnum,+crc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fptoint,+fullfp16,+jsconv,+lse,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+specrestrict,+ssbs,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8a" }
attributes #10 = { noinline "async_entry" "frame-pointer"="non-leaf" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m1" "target-features"="+aes,+altnzcv,+bti,+ccdp,+ccidx,+ccpp,+complxnum,+crc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fptoint,+fullfp16,+jsconv,+lse,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+specrestrict,+ssbs,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8a" }
attributes #11 = { noinline "frame-pointer"="non-leaf" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m1" "target-features"="+aes,+altnzcv,+bti,+ccdp,+ccidx,+ccpp,+complxnum,+crc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fptoint,+fullfp16,+jsconv,+lse,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+specrestrict,+ssbs,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8a" }
attributes #12 = { nounwind memory(inaccessiblemem: readwrite) }
attributes #13 = { noduplicate nomerge nounwind }
attributes #14 = { alwaysinline nounwind "frame-pointer"="non-leaf" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m1" "target-features"="+aes,+altnzcv,+bti,+ccdp,+ccidx,+ccpp,+complxnum,+crc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fptoint,+fullfp16,+jsconv,+lse,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+specrestrict,+ssbs,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8a" }
attributes #15 = { alwaysinline nounwind }
attributes #16 = { mustprogress nofree noinline norecurse nosync nounwind willreturn memory(none) "frame-pointer"="non-leaf" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m1" "target-features"="+aes,+altnzcv,+bti,+ccdp,+ccidx,+ccpp,+complxnum,+crc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fptoint,+fullfp16,+jsconv,+lse,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+specrestrict,+ssbs,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8a" }
attributes #17 = { nofree noinline nosync nounwind memory(none) "frame-pointer"="non-leaf" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m1" "target-features"="+aes,+altnzcv,+bti,+ccdp,+ccidx,+ccpp,+complxnum,+crc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fptoint,+fullfp16,+jsconv,+lse,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+specrestrict,+ssbs,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8a" }
attributes #18 = { noinline nounwind memory(none) "frame-pointer"="non-leaf" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m1" "target-features"="+aes,+altnzcv,+bti,+ccdp,+ccidx,+ccpp,+complxnum,+crc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fptoint,+fullfp16,+jsconv,+lse,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+specrestrict,+ssbs,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8a" }
attributes #19 = { mustprogress nofree noinline nounwind willreturn memory(read) "frame-pointer"="non-leaf" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m1" "target-features"="+aes,+altnzcv,+bti,+ccdp,+ccidx,+ccpp,+complxnum,+crc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fptoint,+fullfp16,+jsconv,+lse,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+specrestrict,+ssbs,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8a" }
attributes #20 = { nounwind memory(argmem: readwrite) }
attributes #21 = { mustprogress nounwind willreturn }
attributes #22 = { cold noreturn nounwind memory(inaccessiblemem: write) }
attributes #23 = { mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #24 = { noinline nounwind "frame-pointer"="non-leaf" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m1" "target-features"="+aes,+altnzcv,+bti,+ccdp,+ccidx,+ccpp,+complxnum,+crc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fptoint,+fullfp16,+jsconv,+lse,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+specrestrict,+ssbs,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8a" }
attributes #25 = { nounwind optsize "frame-pointer"="non-leaf" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m1" "target-features"="+aes,+altnzcv,+bti,+ccdp,+ccidx,+ccpp,+complxnum,+crc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fptoint,+fullfp16,+jsconv,+lse,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+specrestrict,+ssbs,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8a" }
attributes #26 = { mustprogress nofree noinline norecurse nosync nounwind willreturn memory(none) }
attributes #27 = { mustprogress nofree nounwind willreturn memory(read) }
attributes #28 = { nofree nosync nounwind memory(none) }
attributes #29 = { nofree nounwind memory(read) }
attributes #30 = { inlinehint mustprogress nofree norecurse nosync nounwind optsize ssp willreturn memory(none) uwtable(sync) "frame-pointer"="non-leaf" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m1" "target-features"="+aes,+altnzcv,+bti,+ccdp,+ccidx,+ccpp,+complxnum,+crc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fptoint,+fullfp16,+jsconv,+lse,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+specrestrict,+ssbs,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8a" }
attributes #31 = { mustprogress nocallback nofree nounwind willreturn memory(argmem: readwrite) }
attributes #32 = { inlinehint optsize ssp uwtable(sync) "frame-pointer"="non-leaf" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m1" "target-features"="+aes,+altnzcv,+bti,+ccdp,+ccidx,+ccpp,+complxnum,+crc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fptoint,+fullfp16,+jsconv,+lse,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+specrestrict,+ssbs,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8a" }
attributes #33 = { noinline nounwind willreturn memory(read) "frame-pointer"="non-leaf" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m1" "target-features"="+aes,+altnzcv,+bti,+ccdp,+ccidx,+ccpp,+complxnum,+crc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fptoint,+fullfp16,+jsconv,+lse,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+specrestrict,+ssbs,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8a" }
attributes #34 = { nofree nounwind memory(read) "frame-pointer"="non-leaf" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m1" "target-features"="+aes,+altnzcv,+bti,+ccdp,+ccidx,+ccpp,+complxnum,+crc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fptoint,+fullfp16,+jsconv,+lse,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+specrestrict,+ssbs,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8a" }
attributes #35 = { optsize "frame-pointer"="non-leaf" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m1" "target-features"="+aes,+altnzcv,+bti,+ccdp,+ccidx,+ccpp,+complxnum,+crc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fptoint,+fullfp16,+jsconv,+lse,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+specrestrict,+ssbs,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8a" }
attributes #36 = { nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #37 = { nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: readwrite) }
attributes #38 = { nocallback nofree nounwind willreturn memory(argmem: write) }
attributes #39 = { noinline }
attributes #40 = { nounwind memory(none) }
attributes #41 = { nounwind memory(read) }
attributes #42 = { noduplicate }
attributes #43 = { nomerge }
attributes #44 = { nounwind willreturn }
attributes #45 = { nounwind willreturn memory(read) }
attributes #46 = { optsize }
attributes #47 = { nounwind memory(argmem: read) }

!llvm.module.flags = !{!0, !1, !2, !3, !4, !5, !6, !7, !8, !9, !10, !11}
!swift.module.flags = !{!12}
!llvm.linker.options = !{!13, !14, !15, !16, !17, !18, !19, !20, !21, !22, !23, !24, !25, !26, !27, !28, !29, !30, !31, !32, !33, !34, !35, !36, !37, !38, !39, !40}

!0 = !{i32 2, !"SDK Version", [2 x i32] [i32 27, i32 2]}
!1 = !{i32 1, !"Objective-C Version", i32 2}
!2 = !{i32 1, !"Objective-C Image Info Version", i32 0}
!3 = !{i32 1, !"Objective-C Image Info Section", !"__DATA,__objc_imageinfo,regular,no_dead_strip"}
!4 = !{i32 4, !"Objective-C Garbage Collection", i32 100927232}
!5 = !{i32 1, !"Objective-C Class Properties", i32 64}
!6 = !{i32 1, !"Objective-C Enforce ClassRO Pointer Signing", i8 0}
!7 = !{i32 1, !"wchar_size", i32 4}
!8 = !{i32 8, !"PIC Level", i32 2}
!9 = !{i32 7, !"uwtable", i32 1}
!10 = !{i32 7, !"frame-pointer", i32 1}
!11 = !{i32 1, !"Swift Version", i32 7}
!12 = !{!"standard-library", i1 false}
!13 = !{!"-framework", !"_Testing_Foundation"}
!14 = !{!"-lswiftCore"}
!15 = !{!"-lswift_StringProcessing"}
!16 = !{!"-lswift_Concurrency"}
!17 = !{!"-framework", !"Testing"}
!18 = !{!"-lswiftObjectiveC"}
!19 = !{!"-lswift_DarwinFoundation2"}
!20 = !{!"-lswift_DarwinFoundation1"}
!21 = !{!"-lswift_Builtin_float"}
!22 = !{!"-lswift_DarwinFoundation3"}
!23 = !{!"-lswiftDarwin"}
!24 = !{!"-lswiftFoundation"}
!25 = !{!"-framework", !"Foundation"}
!26 = !{!"-lswiftSystem"}
!27 = !{!"-lswiftObservation"}
!28 = !{!"-lswiftCoreFoundation"}
!29 = !{!"-framework", !"CoreFoundation"}
!30 = !{!"-lswiftDispatch"}
!31 = !{!"-framework", !"Combine"}
!32 = !{!"-framework", !"CoreServices"}
!33 = !{!"-framework", !"Security"}
!34 = !{!"-lswiftXPC"}
!35 = !{!"-framework", !"CFNetwork"}
!36 = !{!"-framework", !"DiskArbitration"}
!37 = !{!"-lswiftIOKit"}
!38 = !{!"-framework", !"IOKit"}
!39 = !{!"-lswiftos"}
!40 = !{!"-lobjc"}
!41 = !{}
!42 = !{i64 88}
!43 = !{i64 0, i64 9223372036854775807}
!44 = !{!"branch_weights", !"expected", i32 1, i32 2000}
!45 = !{!"branch_weights", !"expected", i32 2000, i32 1}
