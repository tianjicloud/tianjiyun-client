import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:fl_clash/common/common.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class Picker {
  bool _imagePickerBusy = false;

  /// Runs one image pick at a time: a second request while one is open is
  /// dropped (null), and a platform failure reads as a localized message, not
  /// as the raw exception.
  Future<T?> _exclusively<T>(Future<T?> Function() pick) async {
    if (_imagePickerBusy) return null;
    _imagePickerBusy = true;
    try {
      return await pick();
    } on PlatformException catch (error) {
      if (error.code == 'already_active') return null;
      throw MessageException(currentAppLocalizations.photoLibraryOpenFailed);
    } finally {
      _imagePickerBusy = false;
    }
  }

  Future<File?> pickBackgroundImage() => _exclusively(() async {
    if (system.isAndroid) {
      final selected = await ImagePicker().pickImage(
        source: ImageSource.gallery,
      );
      return selected == null ? null : File(selected.path);
    }
    final selected = await FilePicker.pickFile(type: FileType.image);
    return selected?.path == null ? null : File(selected!.path!);
  });

  Future<PlatformFile?> pickerFile() async {
    return FilePicker.pickFile(initialDirectory: await appPath.downloadDirPath);
  }

  Future<Uri?> saveFile(String fileName, Uint8List bytes) async {
    final uri = await FilePicker.saveFile(
      fileName: fileName,
      initialDirectory: await appPath.downloadDirPath,
      bytes: bytes,
    );
    if (!system.isAndroid && uri != null && uri.scheme == 'file') {
      final file = File(uri.toFilePath());
      await file.safeWriteAsBytes(bytes);
    }
    return uri;
  }

  Future<Uri?> saveFileWithPath(String fileName, String localPath) async {
    final localFile = File(localPath);
    if (!await localFile.exists()) {
      await localFile.create(recursive: true);
    }
    final bytes = await localFile.readAsBytes();
    final uri = await FilePicker.saveFile(
      fileName: fileName,
      initialDirectory: await appPath.downloadDirPath,
      bytes: bytes,
    );
    await localFile.safeDelete();
    return uri;
  }

  Future<String?> pickerConfigQRCode() => _exclusively(_pickConfigQRCode);

  Future<String?> _pickConfigQRCode() async {
    final xFile = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (xFile == null) {
      return null;
    }
    // Not through a throwaway MobileScannerController: disposing one clears
    // the platform scan window of a scanner page that is still open.
    final capture = await MobileScannerPlatform.instance.analyzeImage(
      xFile.path,
      formats: const [BarcodeFormat.qrCode],
    );
    final url = profileUrlFromQrCodes(
      capture?.barcodes.map((barcode) => barcode.rawValue) ?? const [],
    );
    if (url == null) {
      throw MessageException(currentAppLocalizations.pleaseUploadValidQrcode);
    }
    return url;
  }
}

extension PlatformFileExt on PlatformFile {
  Future<Uint8List> readBytes() {
    return readAsBytes();
  }
}

final picker = Picker();
