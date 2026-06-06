import 'dart:ffi';
import 'dart:io' show Platform;

import 'package:ffi/ffi.dart';

// ===========================================================================
// Type aliases for C types
// ===========================================================================

typedef TessBaseAPIPtr = Pointer<Void>;
typedef TessPageIteratorPtr = Pointer<Void>;
typedef TessResultIteratorPtr = Pointer<Void>;
typedef TessMutableIteratorPtr = Pointer<Void>;
typedef TessChoiceIteratorPtr = Pointer<Void>;
typedef TessResultRendererPtr = Pointer<Void>;
typedef EtextDescPtr = Pointer<Void>;
typedef PixPtr = Pointer<Void>;
typedef BoxaPtr = Pointer<Void>;
typedef PixaPtr = Pointer<Void>;

// ===========================================================================
// Native function typedefs (C signatures)
// ===========================================================================

// --- General / Utility ---
typedef TessVersionNative = Pointer<Utf8> Function();
typedef TessDeleteTextNative = Void Function(Pointer<Utf8> text);
typedef TessDeleteTextArrayNative = Void Function(Pointer<Pointer<Utf8>> arr);
typedef TessDeleteIntArrayNative = Void Function(Pointer<Int32> arr);

// --- Renderer creation ---
typedef TessTextRendererCreateNative = TessResultRendererPtr Function(Pointer<Utf8> outputbase);
typedef TessHOcrRendererCreateNative = TessResultRendererPtr Function(Pointer<Utf8> outputbase);
typedef TessHOcrRendererCreate2Native = TessResultRendererPtr Function(Pointer<Utf8> outputbase, Int32 fontInfo);
typedef TessAltoRendererCreateNative = TessResultRendererPtr Function(Pointer<Utf8> outputbase);
typedef TessPAGERendererCreateNative = TessResultRendererPtr Function(Pointer<Utf8> outputbase);
typedef TessTsvRendererCreateNative = TessResultRendererPtr Function(Pointer<Utf8> outputbase);
typedef TessPDFRendererCreateNative = TessResultRendererPtr Function(Pointer<Utf8> outputbase, Pointer<Utf8> datadir, Int32 textonly);
typedef TessUnlvRendererCreateNative = TessResultRendererPtr Function(Pointer<Utf8> outputbase);
typedef TessBoxTextRendererCreateNative = TessResultRendererPtr Function(Pointer<Utf8> outputbase);
typedef TessLSTMBoxRendererCreateNative = TessResultRendererPtr Function(Pointer<Utf8> outputbase);
typedef TessWordStrBoxRendererCreateNative = TessResultRendererPtr Function(Pointer<Utf8> outputbase);

// --- Renderer lifecycle ---
typedef TessDeleteResultRendererNative = Void Function(TessResultRendererPtr renderer);
typedef TessResultRendererInsertNative = Void Function(TessResultRendererPtr renderer, TessResultRendererPtr next);
typedef TessResultRendererNextNative = TessResultRendererPtr Function(TessResultRendererPtr renderer);
typedef TessResultRendererBeginDocumentNative = Int32 Function(TessResultRendererPtr renderer, Pointer<Utf8> title);
typedef TessResultRendererAddImageNative = Int32 Function(TessResultRendererPtr renderer, TessBaseAPIPtr api);
typedef TessResultRendererEndDocumentNative = Int32 Function(TessResultRendererPtr renderer);

// --- Renderer accessors ---
typedef TessResultRendererExtentionNative = Pointer<Utf8> Function(TessResultRendererPtr renderer);
typedef TessResultRendererTitleNative = Pointer<Utf8> Function(TessResultRendererPtr renderer);
typedef TessResultRendererImageNumNative = Int32 Function(TessResultRendererPtr renderer);

// --- Base API lifecycle ---
typedef TessBaseAPICreateNative = TessBaseAPIPtr Function();
typedef TessBaseAPIDeleteNative = Void Function(TessBaseAPIPtr handle);
typedef TessBaseAPIClearNative = Void Function(TessBaseAPIPtr handle);
typedef TessBaseAPIEndNative = Void Function(TessBaseAPIPtr handle);

// --- Base API input/output name ---
typedef TessBaseAPISetInputNameNative = Void Function(TessBaseAPIPtr handle, Pointer<Utf8> name);
typedef TessBaseAPIGetInputNameNative = Pointer<Utf8> Function(TessBaseAPIPtr handle);
typedef TessBaseAPISetOutputNameNative = Void Function(TessBaseAPIPtr handle, Pointer<Utf8> name);

// --- Base API image ---
typedef TessBaseAPISetInputImageNative = Void Function(TessBaseAPIPtr handle, PixPtr pix);
typedef TessBaseAPIGetInputImageNative = PixPtr Function(TessBaseAPIPtr handle);
typedef TessBaseAPIGetSourceYResolutionNative = Int32 Function(TessBaseAPIPtr handle);
typedef TessBaseAPIGetDatapathNative = Pointer<Utf8> Function(TessBaseAPIPtr handle);

// --- Base API variables ---
typedef TessBaseAPISetVariableNative = Int32 Function(TessBaseAPIPtr handle, Pointer<Utf8> name, Pointer<Utf8> value);
typedef TessBaseAPISetDebugVariableNative = Int32 Function(TessBaseAPIPtr handle, Pointer<Utf8> name, Pointer<Utf8> value);
typedef TessBaseAPIGetIntVariableNative = Int32 Function(TessBaseAPIPtr handle, Pointer<Utf8> name, Pointer<Int32> value);
typedef TessBaseAPIGetBoolVariableNative = Int32 Function(TessBaseAPIPtr handle, Pointer<Utf8> name, Pointer<Int32> value);
typedef TessBaseAPIGetDoubleVariableNative = Int32 Function(TessBaseAPIPtr handle, Pointer<Utf8> name, Pointer<Double> value);
typedef TessBaseAPIGetStringVariableNative = Pointer<Utf8> Function(TessBaseAPIPtr handle, Pointer<Utf8> name);
typedef TessBaseAPIPrintVariablesNative = Void Function(TessBaseAPIPtr handle, Pointer<Void> fp);
typedef TessBaseAPIPrintVariablesToFileNative = Int32 Function(TessBaseAPIPtr handle, Pointer<Utf8> filename);

// --- Base API initialization ---
typedef TessBaseAPIInit1Native = Int32 Function(TessBaseAPIPtr handle, Pointer<Utf8> datapath, Pointer<Utf8> language, Int32 oem, Pointer<Pointer<Utf8>> configs, Int32 configsSize);
typedef TessBaseAPIInit2Native = Int32 Function(TessBaseAPIPtr handle, Pointer<Utf8> datapath, Pointer<Utf8> language, Int32 oem);
typedef TessBaseAPIInit3Native = Int32 Function(TessBaseAPIPtr handle, Pointer<Utf8> datapath, Pointer<Utf8> language);
typedef TessBaseAPIInit4Native = Int32 Function(TessBaseAPIPtr handle, Pointer<Utf8> datapath, Pointer<Utf8> language, Int32 mode, Pointer<Pointer<Utf8>> configs, Int32 configsSize, Pointer<Pointer<Utf8>> varsVec, Pointer<Pointer<Utf8>> varsValues, UintPtr varsVecSize, Int32 setOnlyNonDebugParams);
typedef TessBaseAPIInit5Native = Int32 Function(TessBaseAPIPtr handle, Pointer<Uint8> data, Int32 dataSize, Pointer<Utf8> language, Int32 mode, Pointer<Pointer<Utf8>> configs, Int32 configsSize, Pointer<Pointer<Utf8>> varsVec, Pointer<Pointer<Utf8>> varsValues, UintPtr varsVecSize, Int32 setOnlyNonDebugParams);

// --- Base API language queries ---
typedef TessBaseAPIGetInitLanguagesAsStringNative = Pointer<Utf8> Function(TessBaseAPIPtr handle);
typedef TessBaseAPIGetLoadedLanguagesAsVectorNative = Pointer<Pointer<Utf8>> Function(TessBaseAPIPtr handle);
typedef TessBaseAPIGetAvailableLanguagesAsVectorNative = Pointer<Pointer<Utf8>> Function(TessBaseAPIPtr handle);

// --- Base API config & page seg mode ---
typedef TessBaseAPIInitForAnalysePageNative = Void Function(TessBaseAPIPtr handle);
typedef TessBaseAPIReadConfigFileNative = Void Function(TessBaseAPIPtr handle, Pointer<Utf8> filename);
typedef TessBaseAPIReadDebugConfigFileNative = Void Function(TessBaseAPIPtr handle, Pointer<Utf8> filename);
typedef TessBaseAPISetPageSegModeNative = Void Function(TessBaseAPIPtr handle, Int32 mode);
typedef TessBaseAPIGetPageSegModeNative = Int32 Function(TessBaseAPIPtr handle);

// --- Base API image setting ---
typedef TessBaseAPIRectNative = Pointer<Utf8> Function(TessBaseAPIPtr handle, Pointer<Uint8> imagedata, Int32 bytesPerPixel, Int32 bytesPerLine, Int32 left, Int32 top, Int32 width, Int32 height);
typedef TessBaseAPIClearAdaptiveClassifierNative = Void Function(TessBaseAPIPtr handle);
typedef TessBaseAPISetImageNative = Void Function(TessBaseAPIPtr handle, Pointer<Uint8> imagedata, Int32 width, Int32 height, Int32 bytesPerPixel, Int32 bytesPerLine);
typedef TessBaseAPISetImage2Native = Void Function(TessBaseAPIPtr handle, PixPtr pix);
typedef TessBaseAPISetSourceResolutionNative = Void Function(TessBaseAPIPtr handle, Int32 ppi);
typedef TessBaseAPISetRectangleNative = Void Function(TessBaseAPIPtr handle, Int32 left, Int32 top, Int32 width, Int32 height);

// --- Base API layout analysis ---
typedef TessBaseAPIGetThresholdedImageNative = PixPtr Function(TessBaseAPIPtr handle);
typedef TessBaseAPIGetGradientNative = Float Function(TessBaseAPIPtr handle);
typedef TessBaseAPIGetRegionsNative = BoxaPtr Function(TessBaseAPIPtr handle, Pointer<PixaPtr> pixa);
typedef TessBaseAPIGetTextlinesNative = BoxaPtr Function(TessBaseAPIPtr handle, Pointer<PixaPtr> pixa, Pointer<Pointer<Int32>> blockids);
typedef TessBaseAPIGetTextlines1Native = BoxaPtr Function(TessBaseAPIPtr handle, Int32 rawImage, Int32 rawPadding, Pointer<PixaPtr> pixa, Pointer<Pointer<Int32>> blockids, Pointer<Pointer<Int32>> paraids);
typedef TessBaseAPIGetStripsNative = BoxaPtr Function(TessBaseAPIPtr handle, Pointer<PixaPtr> pixa, Pointer<Pointer<Int32>> blockids);
typedef TessBaseAPIGetWordsNative = BoxaPtr Function(TessBaseAPIPtr handle, Pointer<PixaPtr> pixa);
typedef TessBaseAPIGetConnectedComponentsNative = BoxaPtr Function(TessBaseAPIPtr handle, Pointer<PixaPtr> cc);
typedef TessBaseAPIGetComponentImagesNative = BoxaPtr Function(TessBaseAPIPtr handle, Int32 level, Int32 textOnly, Pointer<PixaPtr> pixa, Pointer<Pointer<Int32>> blockids);
typedef TessBaseAPIGetComponentImages1Native = BoxaPtr Function(TessBaseAPIPtr handle, Int32 level, Int32 textOnly, Int32 rawImage, Int32 rawPadding, Pointer<PixaPtr> pixa, Pointer<Pointer<Int32>> blockids, Pointer<Pointer<Int32>> paraids);
typedef TessBaseAPIGetThresholdedImageScaleFactorNative = Int32 Function(TessBaseAPIPtr handle);

// --- Base API recognition ---
typedef TessBaseAPIAnalyseLayoutNative = TessPageIteratorPtr Function(TessBaseAPIPtr handle);
typedef TessBaseAPIRecognizeNative = Int32 Function(TessBaseAPIPtr handle, EtextDescPtr monitor);
typedef TessBaseAPIProcessPagesNative = Int32 Function(TessBaseAPIPtr handle, Pointer<Utf8> filename, Pointer<Utf8> retryConfig, Int32 timeoutMillisec, TessResultRendererPtr renderer);
typedef TessBaseAPIProcessPageNative = Int32 Function(TessBaseAPIPtr handle, PixPtr pix, Int32 pageIndex, Pointer<Utf8> filename, Pointer<Utf8> retryConfig, Int32 timeoutMillisec, TessResultRendererPtr renderer);

// --- Base API iterators ---
typedef TessBaseAPIGetIteratorNative = TessResultIteratorPtr Function(TessBaseAPIPtr handle);
typedef TessBaseAPIGetMutableIteratorNative = TessMutableIteratorPtr Function(TessBaseAPIPtr handle);

// --- Base API text output ---
typedef TessBaseAPIGetUTF8TextNative = Pointer<Utf8> Function(TessBaseAPIPtr handle);
typedef TessBaseAPIGetHOCRTextNative = Pointer<Utf8> Function(TessBaseAPIPtr handle, Int32 pageNumber);
typedef TessBaseAPIGetAltoTextNative = Pointer<Utf8> Function(TessBaseAPIPtr handle, Int32 pageNumber);
typedef TessBaseAPIGetPAGETextNative = Pointer<Utf8> Function(TessBaseAPIPtr handle, Int32 pageNumber);
typedef TessBaseAPIGetTsvTextNative = Pointer<Utf8> Function(TessBaseAPIPtr handle, Int32 pageNumber);
typedef TessBaseAPIGetBoxTextNative = Pointer<Utf8> Function(TessBaseAPIPtr handle, Int32 pageNumber);
typedef TessBaseAPIGetLSTMBoxTextNative = Pointer<Utf8> Function(TessBaseAPIPtr handle, Int32 pageNumber);
typedef TessBaseAPIGetWordStrBoxTextNative = Pointer<Utf8> Function(TessBaseAPIPtr handle, Int32 pageNumber);
typedef TessBaseAPIGetUNLVTextNative = Pointer<Utf8> Function(TessBaseAPIPtr handle);

// --- Base API confidence ---
typedef TessBaseAPIMeanTextConfNative = Int32 Function(TessBaseAPIPtr handle);
typedef TessBaseAPIAllWordConfidencesNative = Pointer<Int32> Function(TessBaseAPIPtr handle);
typedef TessBaseAPIIsValidWordNative = Int32 Function(TessBaseAPIPtr handle, Pointer<Utf8> word);
typedef TessBaseAPIGetTextDirectionNative = Int32 Function(TessBaseAPIPtr handle, Pointer<Int32> outOffset, Pointer<Float> outSlope);

// --- Base API misc ---
typedef TessBaseAPIGetUnicharNative = Pointer<Utf8> Function(TessBaseAPIPtr handle, Int32 unicharId);
typedef TessBaseAPIClearPersistentCacheNative = Void Function(TessBaseAPIPtr handle);
typedef TessBaseAPISetMinOrientationMarginNative = Void Function(TessBaseAPIPtr handle, Double margin);
typedef TessBaseAPINumDawgsNative = Int32 Function(TessBaseAPIPtr handle);
typedef TessBaseAPIOemNative = Int32 Function(TessBaseAPIPtr handle);

// --- Page iterator ---
typedef TessPageIteratorDeleteNative = Void Function(TessPageIteratorPtr handle);
typedef TessPageIteratorCopyNative = TessPageIteratorPtr Function(TessPageIteratorPtr handle);
typedef TessPageIteratorBeginNative = Void Function(TessPageIteratorPtr handle);
typedef TessPageIteratorNextNative = Int32 Function(TessPageIteratorPtr handle, Int32 level);
typedef TessPageIteratorIsAtBeginningOfNative = Int32 Function(TessPageIteratorPtr handle, Int32 level);
typedef TessPageIteratorIsAtFinalElementNative = Int32 Function(TessPageIteratorPtr handle, Int32 level, Int32 element);
typedef TessPageIteratorBoundingBoxNative = Int32 Function(TessPageIteratorPtr handle, Int32 level, Pointer<Int32> left, Pointer<Int32> top, Pointer<Int32> right, Pointer<Int32> bottom);
typedef TessPageIteratorBlockTypeNative = Int32 Function(TessPageIteratorPtr handle);
typedef TessPageIteratorGetBinaryImageNative = PixPtr Function(TessPageIteratorPtr handle, Int32 level);
typedef TessPageIteratorGetImageNative = PixPtr Function(TessPageIteratorPtr handle, Int32 level, Int32 padding, PixPtr originalImage, Pointer<Int32> left, Pointer<Int32> top);
typedef TessPageIteratorBaselineNative = Int32 Function(TessPageIteratorPtr handle, Int32 level, Pointer<Int32> x1, Pointer<Int32> y1, Pointer<Int32> x2, Pointer<Int32> y2);
typedef TessPageIteratorOrientationNative = Void Function(TessPageIteratorPtr handle, Pointer<Int32> orientation, Pointer<Int32> writingDirection, Pointer<Int32> textlineOrder, Pointer<Float> deskewAngle);
typedef TessPageIteratorParagraphInfoNative = Void Function(TessPageIteratorPtr handle, Pointer<Int32> justification, Pointer<Int32> isListItem, Pointer<Int32> isCrown, Pointer<Int32> firstLineIndent);

// --- Result iterator ---
typedef TessResultIteratorDeleteNative = Void Function(TessResultIteratorPtr handle);
typedef TessResultIteratorCopyNative = TessResultIteratorPtr Function(TessResultIteratorPtr handle);
typedef TessResultIteratorGetPageIteratorNative = TessPageIteratorPtr Function(TessResultIteratorPtr handle);
typedef TessResultIteratorGetPageIteratorConstNative = TessPageIteratorPtr Function(TessResultIteratorPtr handle);
typedef TessResultIteratorGetChoiceIteratorNative = TessChoiceIteratorPtr Function(TessResultIteratorPtr handle);
typedef TessResultIteratorNextNative = Int32 Function(TessResultIteratorPtr handle, Int32 level);
typedef TessResultIteratorGetUTF8TextNative = Pointer<Utf8> Function(TessResultIteratorPtr handle, Int32 level);
typedef TessResultIteratorConfidenceNative = Float Function(TessResultIteratorPtr handle, Int32 level);
typedef TessResultIteratorWordRecognitionLanguageNative = Pointer<Utf8> Function(TessResultIteratorPtr handle);
typedef TessResultIteratorWordFontAttributesNative = Pointer<Utf8> Function(TessResultIteratorPtr handle, Pointer<Int32> isBold, Pointer<Int32> isItalic, Pointer<Int32> isUnderlined, Pointer<Int32> isMonospace, Pointer<Int32> isSerif, Pointer<Int32> isSmallcaps, Pointer<Int32> pointsize, Pointer<Int32> fontId);
typedef TessResultIteratorWordIsFromDictionaryNative = Int32 Function(TessResultIteratorPtr handle);
typedef TessResultIteratorWordIsNumericNative = Int32 Function(TessResultIteratorPtr handle);
typedef TessResultIteratorSymbolIsSuperscriptNative = Int32 Function(TessResultIteratorPtr handle);
typedef TessResultIteratorSymbolIsSubscriptNative = Int32 Function(TessResultIteratorPtr handle);
typedef TessResultIteratorSymbolIsDropcapNative = Int32 Function(TessResultIteratorPtr handle);

// --- Choice iterator ---
typedef TessChoiceIteratorDeleteNative = Void Function(TessChoiceIteratorPtr handle);
typedef TessChoiceIteratorNextNative = Int32 Function(TessChoiceIteratorPtr handle);
typedef TessChoiceIteratorGetUTF8TextNative = Pointer<Utf8> Function(TessChoiceIteratorPtr handle);
typedef TessChoiceIteratorConfidenceNative = Float Function(TessChoiceIteratorPtr handle);

// --- Monitor ---
typedef TessMonitorCreateNative = EtextDescPtr Function();
typedef TessMonitorDeleteNative = Void Function(EtextDescPtr monitor);
typedef TessMonitorSetCancelFuncNative = Void Function(EtextDescPtr monitor, Pointer<NativeFunction<Bool Function(Pointer<Void>, Int32)>> cancelFunc);
typedef TessMonitorSetCancelThisNative = Void Function(EtextDescPtr monitor, Pointer<Void> cancelThis);
typedef TessMonitorGetCancelThisNative = Pointer<Void> Function(EtextDescPtr monitor);
typedef TessMonitorSetProgressFuncNative = Void Function(EtextDescPtr monitor, Pointer<NativeFunction<Bool Function(EtextDescPtr, Int32, Int32, Int32, Int32)>> progressFunc);
typedef TessMonitorGetProgressNative = Int32 Function(EtextDescPtr monitor);
typedef TessMonitorSetDeadlineMSecsNative = Void Function(EtextDescPtr monitor, Int32 deadline);

// ===========================================================================
// Dart function typedefs (for lookup)
// ===========================================================================

typedef TessVersionDart = Pointer<Utf8> Function();
typedef TessDeleteTextDart = void Function(Pointer<Utf8> text);
typedef TessDeleteTextArrayDart = void Function(Pointer<Pointer<Utf8>> arr);
typedef TessDeleteIntArrayDart = void Function(Pointer<Int32> arr);

typedef TessTextRendererCreateDart = TessResultRendererPtr Function(Pointer<Utf8> outputbase);
typedef TessHOcrRendererCreateDart = TessResultRendererPtr Function(Pointer<Utf8> outputbase);
typedef TessHOcrRendererCreate2Dart = TessResultRendererPtr Function(Pointer<Utf8> outputbase, int fontInfo);
typedef TessAltoRendererCreateDart = TessResultRendererPtr Function(Pointer<Utf8> outputbase);
typedef TessPAGERendererCreateDart = TessResultRendererPtr Function(Pointer<Utf8> outputbase);
typedef TessTsvRendererCreateDart = TessResultRendererPtr Function(Pointer<Utf8> outputbase);
typedef TessPDFRendererCreateDart = TessResultRendererPtr Function(Pointer<Utf8> outputbase, Pointer<Utf8> datadir, int textonly);
typedef TessUnlvRendererCreateDart = TessResultRendererPtr Function(Pointer<Utf8> outputbase);
typedef TessBoxTextRendererCreateDart = TessResultRendererPtr Function(Pointer<Utf8> outputbase);
typedef TessLSTMBoxRendererCreateDart = TessResultRendererPtr Function(Pointer<Utf8> outputbase);
typedef TessWordStrBoxRendererCreateDart = TessResultRendererPtr Function(Pointer<Utf8> outputbase);

typedef TessDeleteResultRendererDart = void Function(TessResultRendererPtr renderer);
typedef TessResultRendererInsertDart = void Function(TessResultRendererPtr renderer, TessResultRendererPtr next);
typedef TessResultRendererNextDart = TessResultRendererPtr Function(TessResultRendererPtr renderer);
typedef TessResultRendererBeginDocumentDart = int Function(TessResultRendererPtr renderer, Pointer<Utf8> title);
typedef TessResultRendererAddImageDart = int Function(TessResultRendererPtr renderer, TessBaseAPIPtr api);
typedef TessResultRendererEndDocumentDart = int Function(TessResultRendererPtr renderer);

typedef TessResultRendererExtentionDart = Pointer<Utf8> Function(TessResultRendererPtr renderer);
typedef TessResultRendererTitleDart = Pointer<Utf8> Function(TessResultRendererPtr renderer);
typedef TessResultRendererImageNumDart = int Function(TessResultRendererPtr renderer);

typedef TessBaseAPICreateDart = TessBaseAPIPtr Function();
typedef TessBaseAPIDeleteDart = void Function(TessBaseAPIPtr handle);
typedef TessBaseAPIClearDart = void Function(TessBaseAPIPtr handle);
typedef TessBaseAPIEndDart = void Function(TessBaseAPIPtr handle);

typedef TessBaseAPISetInputNameDart = void Function(TessBaseAPIPtr handle, Pointer<Utf8> name);
typedef TessBaseAPIGetInputNameDart = Pointer<Utf8> Function(TessBaseAPIPtr handle);
typedef TessBaseAPISetOutputNameDart = void Function(TessBaseAPIPtr handle, Pointer<Utf8> name);

typedef TessBaseAPISetInputImageDart = void Function(TessBaseAPIPtr handle, PixPtr pix);
typedef TessBaseAPIGetInputImageDart = PixPtr Function(TessBaseAPIPtr handle);
typedef TessBaseAPIGetSourceYResolutionDart = int Function(TessBaseAPIPtr handle);
typedef TessBaseAPIGetDatapathDart = Pointer<Utf8> Function(TessBaseAPIPtr handle);

typedef TessBaseAPISetVariableDart = int Function(TessBaseAPIPtr handle, Pointer<Utf8> name, Pointer<Utf8> value);
typedef TessBaseAPISetDebugVariableDart = int Function(TessBaseAPIPtr handle, Pointer<Utf8> name, Pointer<Utf8> value);
typedef TessBaseAPIGetIntVariableDart = int Function(TessBaseAPIPtr handle, Pointer<Utf8> name, Pointer<Int32> value);
typedef TessBaseAPIGetBoolVariableDart = int Function(TessBaseAPIPtr handle, Pointer<Utf8> name, Pointer<Int32> value);
typedef TessBaseAPIGetDoubleVariableDart = int Function(TessBaseAPIPtr handle, Pointer<Utf8> name, Pointer<Double> value);
typedef TessBaseAPIGetStringVariableDart = Pointer<Utf8> Function(TessBaseAPIPtr handle, Pointer<Utf8> name);
typedef TessBaseAPIPrintVariablesDart = void Function(TessBaseAPIPtr handle, Pointer<Void> fp);
typedef TessBaseAPIPrintVariablesToFileDart = int Function(TessBaseAPIPtr handle, Pointer<Utf8> filename);

typedef TessBaseAPIInit1Dart = int Function(TessBaseAPIPtr handle, Pointer<Utf8> datapath, Pointer<Utf8> language, int oem, Pointer<Pointer<Utf8>> configs, int configsSize);
typedef TessBaseAPIInit2Dart = int Function(TessBaseAPIPtr handle, Pointer<Utf8> datapath, Pointer<Utf8> language, int oem);
typedef TessBaseAPIInit3Dart = int Function(TessBaseAPIPtr handle, Pointer<Utf8> datapath, Pointer<Utf8> language);
typedef TessBaseAPIInit4Dart = int Function(TessBaseAPIPtr handle, Pointer<Utf8> datapath, Pointer<Utf8> language, int mode, Pointer<Pointer<Utf8>> configs, int configsSize, Pointer<Pointer<Utf8>> varsVec, Pointer<Pointer<Utf8>> varsValues, int varsVecSize, int setOnlyNonDebugParams);
typedef TessBaseAPIInit5Dart = int Function(TessBaseAPIPtr handle, Pointer<Uint8> data, int dataSize, Pointer<Utf8> language, int mode, Pointer<Pointer<Utf8>> configs, int configsSize, Pointer<Pointer<Utf8>> varsVec, Pointer<Pointer<Utf8>> varsValues, int varsVecSize, int setOnlyNonDebugParams);

typedef TessBaseAPIGetInitLanguagesAsStringDart = Pointer<Utf8> Function(TessBaseAPIPtr handle);
typedef TessBaseAPIGetLoadedLanguagesAsVectorDart = Pointer<Pointer<Utf8>> Function(TessBaseAPIPtr handle);
typedef TessBaseAPIGetAvailableLanguagesAsVectorDart = Pointer<Pointer<Utf8>> Function(TessBaseAPIPtr handle);

typedef TessBaseAPIInitForAnalysePageDart = void Function(TessBaseAPIPtr handle);
typedef TessBaseAPIReadConfigFileDart = void Function(TessBaseAPIPtr handle, Pointer<Utf8> filename);
typedef TessBaseAPIReadDebugConfigFileDart = void Function(TessBaseAPIPtr handle, Pointer<Utf8> filename);
typedef TessBaseAPISetPageSegModeDart = void Function(TessBaseAPIPtr handle, int mode);
typedef TessBaseAPIGetPageSegModeDart = int Function(TessBaseAPIPtr handle);

typedef TessBaseAPIRectDart = Pointer<Utf8> Function(TessBaseAPIPtr handle, Pointer<Uint8> imagedata, int bytesPerPixel, int bytesPerLine, int left, int top, int width, int height);
typedef TessBaseAPIClearAdaptiveClassifierDart = void Function(TessBaseAPIPtr handle);
typedef TessBaseAPISetImageDart = void Function(TessBaseAPIPtr handle, Pointer<Uint8> imagedata, int width, int height, int bytesPerPixel, int bytesPerLine);
typedef TessBaseAPISetImage2Dart = void Function(TessBaseAPIPtr handle, PixPtr pix);
typedef TessBaseAPISetSourceResolutionDart = void Function(TessBaseAPIPtr handle, int ppi);
typedef TessBaseAPISetRectangleDart = void Function(TessBaseAPIPtr handle, int left, int top, int width, int height);

typedef TessBaseAPIGetThresholdedImageDart = PixPtr Function(TessBaseAPIPtr handle);
typedef TessBaseAPIGetGradientDart = double Function(TessBaseAPIPtr handle);
typedef TessBaseAPIGetRegionsDart = BoxaPtr Function(TessBaseAPIPtr handle, Pointer<PixaPtr> pixa);
typedef TessBaseAPIGetTextlinesDart = BoxaPtr Function(TessBaseAPIPtr handle, Pointer<PixaPtr> pixa, Pointer<Pointer<Int32>> blockids);
typedef TessBaseAPIGetTextlines1Dart = BoxaPtr Function(TessBaseAPIPtr handle, int rawImage, int rawPadding, Pointer<PixaPtr> pixa, Pointer<Pointer<Int32>> blockids, Pointer<Pointer<Int32>> paraids);
typedef TessBaseAPIGetStripsDart = BoxaPtr Function(TessBaseAPIPtr handle, Pointer<PixaPtr> pixa, Pointer<Pointer<Int32>> blockids);
typedef TessBaseAPIGetWordsDart = BoxaPtr Function(TessBaseAPIPtr handle, Pointer<PixaPtr> pixa);
typedef TessBaseAPIGetConnectedComponentsDart = BoxaPtr Function(TessBaseAPIPtr handle, Pointer<PixaPtr> cc);
typedef TessBaseAPIGetComponentImagesDart = BoxaPtr Function(TessBaseAPIPtr handle, int level, int textOnly, Pointer<PixaPtr> pixa, Pointer<Pointer<Int32>> blockids);
typedef TessBaseAPIGetComponentImages1Dart = BoxaPtr Function(TessBaseAPIPtr handle, int level, int textOnly, int rawImage, int rawPadding, Pointer<PixaPtr> pixa, Pointer<Pointer<Int32>> blockids, Pointer<Pointer<Int32>> paraids);
typedef TessBaseAPIGetThresholdedImageScaleFactorDart = int Function(TessBaseAPIPtr handle);

typedef TessBaseAPIAnalyseLayoutDart = TessPageIteratorPtr Function(TessBaseAPIPtr handle);
typedef TessBaseAPIRecognizeDart = int Function(TessBaseAPIPtr handle, EtextDescPtr monitor);
typedef TessBaseAPIProcessPagesDart = int Function(TessBaseAPIPtr handle, Pointer<Utf8> filename, Pointer<Utf8> retryConfig, int timeoutMillisec, TessResultRendererPtr renderer);
typedef TessBaseAPIProcessPageDart = int Function(TessBaseAPIPtr handle, PixPtr pix, int pageIndex, Pointer<Utf8> filename, Pointer<Utf8> retryConfig, int timeoutMillisec, TessResultRendererPtr renderer);

typedef TessBaseAPIGetIteratorDart = TessResultIteratorPtr Function(TessBaseAPIPtr handle);
typedef TessBaseAPIGetMutableIteratorDart = TessMutableIteratorPtr Function(TessBaseAPIPtr handle);

typedef TessBaseAPIGetUTF8TextDart = Pointer<Utf8> Function(TessBaseAPIPtr handle);
typedef TessBaseAPIGetHOCRTextDart = Pointer<Utf8> Function(TessBaseAPIPtr handle, int pageNumber);
typedef TessBaseAPIGetAltoTextDart = Pointer<Utf8> Function(TessBaseAPIPtr handle, int pageNumber);
typedef TessBaseAPIGetPAGETextDart = Pointer<Utf8> Function(TessBaseAPIPtr handle, int pageNumber);
typedef TessBaseAPIGetTsvTextDart = Pointer<Utf8> Function(TessBaseAPIPtr handle, int pageNumber);
typedef TessBaseAPIGetBoxTextDart = Pointer<Utf8> Function(TessBaseAPIPtr handle, int pageNumber);
typedef TessBaseAPIGetLSTMBoxTextDart = Pointer<Utf8> Function(TessBaseAPIPtr handle, int pageNumber);
typedef TessBaseAPIGetWordStrBoxTextDart = Pointer<Utf8> Function(TessBaseAPIPtr handle, int pageNumber);
typedef TessBaseAPIGetUNLVTextDart = Pointer<Utf8> Function(TessBaseAPIPtr handle);

typedef TessBaseAPIMeanTextConfDart = int Function(TessBaseAPIPtr handle);
typedef TessBaseAPIAllWordConfidencesDart = Pointer<Int32> Function(TessBaseAPIPtr handle);
typedef TessBaseAPIIsValidWordDart = int Function(TessBaseAPIPtr handle, Pointer<Utf8> word);
typedef TessBaseAPIGetTextDirectionDart = int Function(TessBaseAPIPtr handle, Pointer<Int32> outOffset, Pointer<Float> outSlope);

typedef TessBaseAPIGetUnicharDart = Pointer<Utf8> Function(TessBaseAPIPtr handle, int unicharId);
typedef TessBaseAPIClearPersistentCacheDart = void Function(TessBaseAPIPtr handle);
typedef TessBaseAPISetMinOrientationMarginDart = void Function(TessBaseAPIPtr handle, double margin);
typedef TessBaseAPINumDawgsDart = int Function(TessBaseAPIPtr handle);
typedef TessBaseAPIOemDart = int Function(TessBaseAPIPtr handle);

typedef TessPageIteratorDeleteDart = void Function(TessPageIteratorPtr handle);
typedef TessPageIteratorCopyDart = TessPageIteratorPtr Function(TessPageIteratorPtr handle);
typedef TessPageIteratorBeginDart = void Function(TessPageIteratorPtr handle);
typedef TessPageIteratorNextDart = int Function(TessPageIteratorPtr handle, int level);
typedef TessPageIteratorIsAtBeginningOfDart = int Function(TessPageIteratorPtr handle, int level);
typedef TessPageIteratorIsAtFinalElementDart = int Function(TessPageIteratorPtr handle, int level, int element);
typedef TessPageIteratorBoundingBoxDart = int Function(TessPageIteratorPtr handle, int level, Pointer<Int32> left, Pointer<Int32> top, Pointer<Int32> right, Pointer<Int32> bottom);
typedef TessPageIteratorBlockTypeDart = int Function(TessPageIteratorPtr handle);
typedef TessPageIteratorGetBinaryImageDart = PixPtr Function(TessPageIteratorPtr handle, int level);
typedef TessPageIteratorGetImageDart = PixPtr Function(TessPageIteratorPtr handle, int level, int padding, PixPtr originalImage, Pointer<Int32> left, Pointer<Int32> top);
typedef TessPageIteratorBaselineDart = int Function(TessPageIteratorPtr handle, int level, Pointer<Int32> x1, Pointer<Int32> y1, Pointer<Int32> x2, Pointer<Int32> y2);
typedef TessPageIteratorOrientationDart = void Function(TessPageIteratorPtr handle, Pointer<Int32> orientation, Pointer<Int32> writingDirection, Pointer<Int32> textlineOrder, Pointer<Float> deskewAngle);
typedef TessPageIteratorParagraphInfoDart = void Function(TessPageIteratorPtr handle, Pointer<Int32> justification, Pointer<Int32> isListItem, Pointer<Int32> isCrown, Pointer<Int32> firstLineIndent);

typedef TessResultIteratorDeleteDart = void Function(TessResultIteratorPtr handle);
typedef TessResultIteratorCopyDart = TessResultIteratorPtr Function(TessResultIteratorPtr handle);
typedef TessResultIteratorGetPageIteratorDart = TessPageIteratorPtr Function(TessResultIteratorPtr handle);
typedef TessResultIteratorGetPageIteratorConstDart = TessPageIteratorPtr Function(TessResultIteratorPtr handle);
typedef TessResultIteratorGetChoiceIteratorDart = TessChoiceIteratorPtr Function(TessResultIteratorPtr handle);
typedef TessResultIteratorNextDart = int Function(TessResultIteratorPtr handle, int level);
typedef TessResultIteratorGetUTF8TextDart = Pointer<Utf8> Function(TessResultIteratorPtr handle, int level);
typedef TessResultIteratorConfidenceDart = double Function(TessResultIteratorPtr handle, int level);
typedef TessResultIteratorWordRecognitionLanguageDart = Pointer<Utf8> Function(TessResultIteratorPtr handle);
typedef TessResultIteratorWordFontAttributesDart = Pointer<Utf8> Function(TessResultIteratorPtr handle, Pointer<Int32> isBold, Pointer<Int32> isItalic, Pointer<Int32> isUnderlined, Pointer<Int32> isMonospace, Pointer<Int32> isSerif, Pointer<Int32> isSmallcaps, Pointer<Int32> pointsize, Pointer<Int32> fontId);
typedef TessResultIteratorWordIsFromDictionaryDart = int Function(TessResultIteratorPtr handle);
typedef TessResultIteratorWordIsNumericDart = int Function(TessResultIteratorPtr handle);
typedef TessResultIteratorSymbolIsSuperscriptDart = int Function(TessResultIteratorPtr handle);
typedef TessResultIteratorSymbolIsSubscriptDart = int Function(TessResultIteratorPtr handle);
typedef TessResultIteratorSymbolIsDropcapDart = int Function(TessResultIteratorPtr handle);

typedef TessChoiceIteratorDeleteDart = void Function(TessChoiceIteratorPtr handle);
typedef TessChoiceIteratorNextDart = int Function(TessChoiceIteratorPtr handle);
typedef TessChoiceIteratorGetUTF8TextDart = Pointer<Utf8> Function(TessChoiceIteratorPtr handle);
typedef TessChoiceIteratorConfidenceDart = double Function(TessChoiceIteratorPtr handle);

typedef TessMonitorCreateDart = EtextDescPtr Function();
typedef TessMonitorDeleteDart = void Function(EtextDescPtr monitor);
typedef TessMonitorSetCancelFuncDart = void Function(EtextDescPtr monitor, Pointer<NativeFunction<Bool Function(Pointer<Void>, Int32)>> cancelFunc);
typedef TessMonitorSetCancelThisDart = void Function(EtextDescPtr monitor, Pointer<Void> cancelThis);
typedef TessMonitorGetCancelThisDart = Pointer<Void> Function(EtextDescPtr monitor);
typedef TessMonitorSetProgressFuncDart = void Function(EtextDescPtr monitor, Pointer<NativeFunction<Bool Function(EtextDescPtr, Int32, Int32, Int32, Int32)>> progressFunc);
typedef TessMonitorGetProgressDart = int Function(EtextDescPtr monitor);
typedef TessMonitorSetDeadlineMSecsDart = void Function(EtextDescPtr monitor, int deadline);

// ===========================================================================
// TesseractBindings class — loads the native library and resolves symbols
// ===========================================================================

class TesseractBindings {
  TesseractBindings(DynamicLibrary lib) {
    // General / Utility
    TessVersion = lib.lookupFunction<TessVersionNative, TessVersionDart>('TessVersion');
    TessDeleteText = lib.lookupFunction<TessDeleteTextNative, TessDeleteTextDart>('TessDeleteText');
    TessDeleteTextArray = lib.lookupFunction<TessDeleteTextArrayNative, TessDeleteTextArrayDart>('TessDeleteTextArray');
    TessDeleteIntArray = lib.lookupFunction<TessDeleteIntArrayNative, TessDeleteIntArrayDart>('TessDeleteIntArray');

    // Renderer creation
    TessTextRendererCreate = lib.lookupFunction<TessTextRendererCreateNative, TessTextRendererCreateDart>('TessTextRendererCreate');
    TessHOcrRendererCreate = lib.lookupFunction<TessHOcrRendererCreateNative, TessHOcrRendererCreateDart>('TessHOcrRendererCreate');
    TessHOcrRendererCreate2 = lib.lookupFunction<TessHOcrRendererCreate2Native, TessHOcrRendererCreate2Dart>('TessHOcrRendererCreate2');
    TessAltoRendererCreate = lib.lookupFunction<TessAltoRendererCreateNative, TessAltoRendererCreateDart>('TessAltoRendererCreate');
    TessPAGERendererCreate = lib.lookupFunction<TessPAGERendererCreateNative, TessPAGERendererCreateDart>('TessPAGERendererCreate');
    TessTsvRendererCreate = lib.lookupFunction<TessTsvRendererCreateNative, TessTsvRendererCreateDart>('TessTsvRendererCreate');
    TessPDFRendererCreate = lib.lookupFunction<TessPDFRendererCreateNative, TessPDFRendererCreateDart>('TessPDFRendererCreate');
    TessUnlvRendererCreate = lib.lookupFunction<TessUnlvRendererCreateNative, TessUnlvRendererCreateDart>('TessUnlvRendererCreate');
    TessBoxTextRendererCreate = lib.lookupFunction<TessBoxTextRendererCreateNative, TessBoxTextRendererCreateDart>('TessBoxTextRendererCreate');
    TessLSTMBoxRendererCreate = lib.lookupFunction<TessLSTMBoxRendererCreateNative, TessLSTMBoxRendererCreateDart>('TessLSTMBoxRendererCreate');
    TessWordStrBoxRendererCreate = lib.lookupFunction<TessWordStrBoxRendererCreateNative, TessWordStrBoxRendererCreateDart>('TessWordStrBoxRendererCreate');

    // Renderer lifecycle
    TessDeleteResultRenderer = lib.lookupFunction<TessDeleteResultRendererNative, TessDeleteResultRendererDart>('TessDeleteResultRenderer');
    TessResultRendererInsert = lib.lookupFunction<TessResultRendererInsertNative, TessResultRendererInsertDart>('TessResultRendererInsert');
    TessResultRendererNext = lib.lookupFunction<TessResultRendererNextNative, TessResultRendererNextDart>('TessResultRendererNext');
    TessResultRendererBeginDocument = lib.lookupFunction<TessResultRendererBeginDocumentNative, TessResultRendererBeginDocumentDart>('TessResultRendererBeginDocument');
    TessResultRendererAddImage = lib.lookupFunction<TessResultRendererAddImageNative, TessResultRendererAddImageDart>('TessResultRendererAddImage');
    TessResultRendererEndDocument = lib.lookupFunction<TessResultRendererEndDocumentNative, TessResultRendererEndDocumentDart>('TessResultRendererEndDocument');

    // Renderer accessors
    TessResultRendererExtention = lib.lookupFunction<TessResultRendererExtentionNative, TessResultRendererExtentionDart>('TessResultRendererExtention');
    TessResultRendererTitle = lib.lookupFunction<TessResultRendererTitleNative, TessResultRendererTitleDart>('TessResultRendererTitle');
    TessResultRendererImageNum = lib.lookupFunction<TessResultRendererImageNumNative, TessResultRendererImageNumDart>('TessResultRendererImageNum');

    // Base API lifecycle
    TessBaseAPICreate = lib.lookupFunction<TessBaseAPICreateNative, TessBaseAPICreateDart>('TessBaseAPICreate');
    TessBaseAPIDelete = lib.lookupFunction<TessBaseAPIDeleteNative, TessBaseAPIDeleteDart>('TessBaseAPIDelete');
    TessBaseAPIClear = lib.lookupFunction<TessBaseAPIClearNative, TessBaseAPIClearDart>('TessBaseAPIClear');
    TessBaseAPIEnd = lib.lookupFunction<TessBaseAPIEndNative, TessBaseAPIEndDart>('TessBaseAPIEnd');

    // Base API input/output name
    TessBaseAPISetInputName = lib.lookupFunction<TessBaseAPISetInputNameNative, TessBaseAPISetInputNameDart>('TessBaseAPISetInputName');
    TessBaseAPIGetInputName = lib.lookupFunction<TessBaseAPIGetInputNameNative, TessBaseAPIGetInputNameDart>('TessBaseAPIGetInputName');
    TessBaseAPISetOutputName = lib.lookupFunction<TessBaseAPISetOutputNameNative, TessBaseAPISetOutputNameDart>('TessBaseAPISetOutputName');

    // Base API image
    TessBaseAPISetInputImage = lib.lookupFunction<TessBaseAPISetInputImageNative, TessBaseAPISetInputImageDart>('TessBaseAPISetInputImage');
    TessBaseAPIGetInputImage = lib.lookupFunction<TessBaseAPIGetInputImageNative, TessBaseAPIGetInputImageDart>('TessBaseAPIGetInputImage');
    TessBaseAPIGetSourceYResolution = lib.lookupFunction<TessBaseAPIGetSourceYResolutionNative, TessBaseAPIGetSourceYResolutionDart>('TessBaseAPIGetSourceYResolution');
    TessBaseAPIGetDatapath = lib.lookupFunction<TessBaseAPIGetDatapathNative, TessBaseAPIGetDatapathDart>('TessBaseAPIGetDatapath');

    // Base API variables
    TessBaseAPISetVariable = lib.lookupFunction<TessBaseAPISetVariableNative, TessBaseAPISetVariableDart>('TessBaseAPISetVariable');
    TessBaseAPISetDebugVariable = lib.lookupFunction<TessBaseAPISetDebugVariableNative, TessBaseAPISetDebugVariableDart>('TessBaseAPISetDebugVariable');
    TessBaseAPIGetIntVariable = lib.lookupFunction<TessBaseAPIGetIntVariableNative, TessBaseAPIGetIntVariableDart>('TessBaseAPIGetIntVariable');
    TessBaseAPIGetBoolVariable = lib.lookupFunction<TessBaseAPIGetBoolVariableNative, TessBaseAPIGetBoolVariableDart>('TessBaseAPIGetBoolVariable');
    TessBaseAPIGetDoubleVariable = lib.lookupFunction<TessBaseAPIGetDoubleVariableNative, TessBaseAPIGetDoubleVariableDart>('TessBaseAPIGetDoubleVariable');
    TessBaseAPIGetStringVariable = lib.lookupFunction<TessBaseAPIGetStringVariableNative, TessBaseAPIGetStringVariableDart>('TessBaseAPIGetStringVariable');
    TessBaseAPIPrintVariablesToFile = lib.lookupFunction<TessBaseAPIPrintVariablesToFileNative, TessBaseAPIPrintVariablesToFileDart>('TessBaseAPIPrintVariablesToFile');

    // Base API initialization
    TessBaseAPIInit1 = lib.lookupFunction<TessBaseAPIInit1Native, TessBaseAPIInit1Dart>('TessBaseAPIInit1');
    TessBaseAPIInit2 = lib.lookupFunction<TessBaseAPIInit2Native, TessBaseAPIInit2Dart>('TessBaseAPIInit2');
    TessBaseAPIInit3 = lib.lookupFunction<TessBaseAPIInit3Native, TessBaseAPIInit3Dart>('TessBaseAPIInit3');
    TessBaseAPIInit4 = lib.lookupFunction<TessBaseAPIInit4Native, TessBaseAPIInit4Dart>('TessBaseAPIInit4');

    // Base API language queries
    TessBaseAPIGetInitLanguagesAsString = lib.lookupFunction<TessBaseAPIGetInitLanguagesAsStringNative, TessBaseAPIGetInitLanguagesAsStringDart>('TessBaseAPIGetInitLanguagesAsString');
    TessBaseAPIGetLoadedLanguagesAsVector = lib.lookupFunction<TessBaseAPIGetLoadedLanguagesAsVectorNative, TessBaseAPIGetLoadedLanguagesAsVectorDart>('TessBaseAPIGetLoadedLanguagesAsVector');
    TessBaseAPIGetAvailableLanguagesAsVector = lib.lookupFunction<TessBaseAPIGetAvailableLanguagesAsVectorNative, TessBaseAPIGetAvailableLanguagesAsVectorDart>('TessBaseAPIGetAvailableLanguagesAsVector');

    // Base API config & page seg mode
    TessBaseAPIReadConfigFile = lib.lookupFunction<TessBaseAPIReadConfigFileNative, TessBaseAPIReadConfigFileDart>('TessBaseAPIReadConfigFile');
    TessBaseAPISetPageSegMode = lib.lookupFunction<TessBaseAPISetPageSegModeNative, TessBaseAPISetPageSegModeDart>('TessBaseAPISetPageSegMode');
    TessBaseAPIGetPageSegMode = lib.lookupFunction<TessBaseAPIGetPageSegModeNative, TessBaseAPIGetPageSegModeDart>('TessBaseAPIGetPageSegMode');

    // Base API image setting
    TessBaseAPISetImage = lib.lookupFunction<TessBaseAPISetImageNative, TessBaseAPISetImageDart>('TessBaseAPISetImage');
    TessBaseAPISetImage2 = lib.lookupFunction<TessBaseAPISetImage2Native, TessBaseAPISetImage2Dart>('TessBaseAPISetImage2');
    TessBaseAPISetSourceResolution = lib.lookupFunction<TessBaseAPISetSourceResolutionNative, TessBaseAPISetSourceResolutionDart>('TessBaseAPISetSourceResolution');
    TessBaseAPISetRectangle = lib.lookupFunction<TessBaseAPISetRectangleNative, TessBaseAPISetRectangleDart>('TessBaseAPISetRectangle');
    TessBaseAPIClearAdaptiveClassifier = lib.lookupFunction<TessBaseAPIClearAdaptiveClassifierNative, TessBaseAPIClearAdaptiveClassifierDart>('TessBaseAPIClearAdaptiveClassifier');

    // Base API recognition
    TessBaseAPIRecognize = lib.lookupFunction<TessBaseAPIRecognizeNative, TessBaseAPIRecognizeDart>('TessBaseAPIRecognize');
    TessBaseAPIProcessPages = lib.lookupFunction<TessBaseAPIProcessPagesNative, TessBaseAPIProcessPagesDart>('TessBaseAPIProcessPages');

    // Base API iterators
    TessBaseAPIGetIterator = lib.lookupFunction<TessBaseAPIGetIteratorNative, TessBaseAPIGetIteratorDart>('TessBaseAPIGetIterator');

    // Base API text output
    TessBaseAPIGetUTF8Text = lib.lookupFunction<TessBaseAPIGetUTF8TextNative, TessBaseAPIGetUTF8TextDart>('TessBaseAPIGetUTF8Text');
    TessBaseAPIGetHOCRText = lib.lookupFunction<TessBaseAPIGetHOCRTextNative, TessBaseAPIGetHOCRTextDart>('TessBaseAPIGetHOCRText');

    // Base API confidence
    TessBaseAPIMeanTextConf = lib.lookupFunction<TessBaseAPIMeanTextConfNative, TessBaseAPIMeanTextConfDart>('TessBaseAPIMeanTextConf');
    TessBaseAPIAllWordConfidences = lib.lookupFunction<TessBaseAPIAllWordConfidencesNative, TessBaseAPIAllWordConfidencesDart>('TessBaseAPIAllWordConfidences');

    // Page iterator
    TessPageIteratorDelete = lib.lookupFunction<TessPageIteratorDeleteNative, TessPageIteratorDeleteDart>('TessPageIteratorDelete');
    TessPageIteratorNext = lib.lookupFunction<TessPageIteratorNextNative, TessPageIteratorNextDart>('TessPageIteratorNext');
    TessPageIteratorBoundingBox = lib.lookupFunction<TessPageIteratorBoundingBoxNative, TessPageIteratorBoundingBoxDart>('TessPageIteratorBoundingBox');
    TessPageIteratorBlockType = lib.lookupFunction<TessPageIteratorBlockTypeNative, TessPageIteratorBlockTypeDart>('TessPageIteratorBlockType');

    // Result iterator
    TessResultIteratorDelete = lib.lookupFunction<TessResultIteratorDeleteNative, TessResultIteratorDeleteDart>('TessResultIteratorDelete');
    TessResultIteratorNext = lib.lookupFunction<TessResultIteratorNextNative, TessResultIteratorNextDart>('TessResultIteratorNext');
    TessResultIteratorGetUTF8Text = lib.lookupFunction<TessResultIteratorGetUTF8TextNative, TessResultIteratorGetUTF8TextDart>('TessResultIteratorGetUTF8Text');
    TessResultIteratorConfidence = lib.lookupFunction<TessResultIteratorConfidenceNative, TessResultIteratorConfidenceDart>('TessResultIteratorConfidence');
    TessResultIteratorGetPageIterator = lib.lookupFunction<TessResultIteratorGetPageIteratorNative, TessResultIteratorGetPageIteratorDart>('TessResultIteratorGetPageIterator');

    // Monitor
    TessMonitorCreate = lib.lookupFunction<TessMonitorCreateNative, TessMonitorCreateDart>('TessMonitorCreate');
    TessMonitorDelete = lib.lookupFunction<TessMonitorDeleteNative, TessMonitorDeleteDart>('TessMonitorDelete');
    TessMonitorGetProgress = lib.lookupFunction<TessMonitorGetProgressNative, TessMonitorGetProgressDart>('TessMonitorGetProgress');
    TessMonitorSetDeadlineMSecs = lib.lookupFunction<TessMonitorSetDeadlineMSecsNative, TessMonitorSetDeadlineMSecsDart>('TessMonitorSetDeadlineMSecs');
  }

  // General / Utility
  late final TessVersionDart TessVersion;
  late final TessDeleteTextDart TessDeleteText;
  late final TessDeleteTextArrayDart TessDeleteTextArray;
  late final TessDeleteIntArrayDart TessDeleteIntArray;

  // Renderer creation
  late final TessTextRendererCreateDart TessTextRendererCreate;
  late final TessHOcrRendererCreateDart TessHOcrRendererCreate;
  late final TessHOcrRendererCreate2Dart TessHOcrRendererCreate2;
  late final TessAltoRendererCreateDart TessAltoRendererCreate;
  late final TessPAGERendererCreateDart TessPAGERendererCreate;
  late final TessTsvRendererCreateDart TessTsvRendererCreate;
  late final TessPDFRendererCreateDart TessPDFRendererCreate;
  late final TessUnlvRendererCreateDart TessUnlvRendererCreate;
  late final TessBoxTextRendererCreateDart TessBoxTextRendererCreate;
  late final TessLSTMBoxRendererCreateDart TessLSTMBoxRendererCreate;
  late final TessWordStrBoxRendererCreateDart TessWordStrBoxRendererCreate;

  // Renderer lifecycle
  late final TessDeleteResultRendererDart TessDeleteResultRenderer;
  late final TessResultRendererInsertDart TessResultRendererInsert;
  late final TessResultRendererNextDart TessResultRendererNext;
  late final TessResultRendererBeginDocumentDart TessResultRendererBeginDocument;
  late final TessResultRendererAddImageDart TessResultRendererAddImage;
  late final TessResultRendererEndDocumentDart TessResultRendererEndDocument;

  // Renderer accessors
  late final TessResultRendererExtentionDart TessResultRendererExtention;
  late final TessResultRendererTitleDart TessResultRendererTitle;
  late final TessResultRendererImageNumDart TessResultRendererImageNum;

  // Base API lifecycle
  late final TessBaseAPICreateDart TessBaseAPICreate;
  late final TessBaseAPIDeleteDart TessBaseAPIDelete;
  late final TessBaseAPIClearDart TessBaseAPIClear;
  late final TessBaseAPIEndDart TessBaseAPIEnd;

  // Base API input/output name
  late final TessBaseAPISetInputNameDart TessBaseAPISetInputName;
  late final TessBaseAPIGetInputNameDart TessBaseAPIGetInputName;
  late final TessBaseAPISetOutputNameDart TessBaseAPISetOutputName;

  // Base API image
  late final TessBaseAPISetInputImageDart TessBaseAPISetInputImage;
  late final TessBaseAPIGetInputImageDart TessBaseAPIGetInputImage;
  late final TessBaseAPIGetSourceYResolutionDart TessBaseAPIGetSourceYResolution;
  late final TessBaseAPIGetDatapathDart TessBaseAPIGetDatapath;

  // Base API variables
  late final TessBaseAPISetVariableDart TessBaseAPISetVariable;
  late final TessBaseAPISetDebugVariableDart TessBaseAPISetDebugVariable;
  late final TessBaseAPIGetIntVariableDart TessBaseAPIGetIntVariable;
  late final TessBaseAPIGetBoolVariableDart TessBaseAPIGetBoolVariable;
  late final TessBaseAPIGetDoubleVariableDart TessBaseAPIGetDoubleVariable;
  late final TessBaseAPIGetStringVariableDart TessBaseAPIGetStringVariable;
  late final TessBaseAPIPrintVariablesToFileDart TessBaseAPIPrintVariablesToFile;

  // Base API initialization
  late final TessBaseAPIInit1Dart TessBaseAPIInit1;
  late final TessBaseAPIInit2Dart TessBaseAPIInit2;
  late final TessBaseAPIInit3Dart TessBaseAPIInit3;
  late final TessBaseAPIInit4Dart TessBaseAPIInit4;

  // Base API language queries
  late final TessBaseAPIGetInitLanguagesAsStringDart TessBaseAPIGetInitLanguagesAsString;
  late final TessBaseAPIGetLoadedLanguagesAsVectorDart TessBaseAPIGetLoadedLanguagesAsVector;
  late final TessBaseAPIGetAvailableLanguagesAsVectorDart TessBaseAPIGetAvailableLanguagesAsVector;

  // Base API config & page seg mode
  late final TessBaseAPIReadConfigFileDart TessBaseAPIReadConfigFile;
  late final TessBaseAPISetPageSegModeDart TessBaseAPISetPageSegMode;
  late final TessBaseAPIGetPageSegModeDart TessBaseAPIGetPageSegMode;

  // Base API image setting
  late final TessBaseAPISetImageDart TessBaseAPISetImage;
  late final TessBaseAPISetImage2Dart TessBaseAPISetImage2;
  late final TessBaseAPISetSourceResolutionDart TessBaseAPISetSourceResolution;
  late final TessBaseAPISetRectangleDart TessBaseAPISetRectangle;
  late final TessBaseAPIClearAdaptiveClassifierDart TessBaseAPIClearAdaptiveClassifier;

  // Base API recognition
  late final TessBaseAPIRecognizeDart TessBaseAPIRecognize;
  late final TessBaseAPIProcessPagesDart TessBaseAPIProcessPages;

  // Base API iterators
  late final TessBaseAPIGetIteratorDart TessBaseAPIGetIterator;

  // Base API text output
  late final TessBaseAPIGetUTF8TextDart TessBaseAPIGetUTF8Text;
  late final TessBaseAPIGetHOCRTextDart TessBaseAPIGetHOCRText;

  // Base API confidence
  late final TessBaseAPIMeanTextConfDart TessBaseAPIMeanTextConf;
  late final TessBaseAPIAllWordConfidencesDart TessBaseAPIAllWordConfidences;

  // Page iterator
  late final TessPageIteratorDeleteDart TessPageIteratorDelete;
  late final TessPageIteratorNextDart TessPageIteratorNext;
  late final TessPageIteratorBoundingBoxDart TessPageIteratorBoundingBox;
  late final TessPageIteratorBlockTypeDart TessPageIteratorBlockType;

  // Result iterator
  late final TessResultIteratorDeleteDart TessResultIteratorDelete;
  late final TessResultIteratorNextDart TessResultIteratorNext;
  late final TessResultIteratorGetUTF8TextDart TessResultIteratorGetUTF8Text;
  late final TessResultIteratorConfidenceDart TessResultIteratorConfidence;
  late final TessResultIteratorGetPageIteratorDart TessResultIteratorGetPageIterator;

  // Monitor
  late final TessMonitorCreateDart TessMonitorCreate;
  late final TessMonitorDeleteDart TessMonitorDelete;
  late final TessMonitorGetProgressDart TessMonitorGetProgress;
  late final TessMonitorSetDeadlineMSecsDart TessMonitorSetDeadlineMSecs;
}

// ===========================================================================
// Library loader
// ===========================================================================

DynamicLibrary loadTesseractLibrary() {
  if (Platform.isWindows) {
    return DynamicLibrary.open('tesseract.dll');
  } else if (Platform.isLinux) {
    return DynamicLibrary.open('libtesseract.so');
  } else if (Platform.isAndroid) {
    return DynamicLibrary.open('libtesseract.so');
  } else if (Platform.isMacOS) {
    return DynamicLibrary.open('libtesseract.dylib');
  } else {
    throw UnsupportedError('Platform not supported: ${Platform.operatingSystem}');
  }
}
