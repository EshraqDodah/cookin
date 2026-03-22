import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';

class CloudinaryService {
  final String cloudName = "dhg6elhpj";
  final String uploadPreset = "cookin";

  Future<String> uploadImage(XFile image) async {
    final dio = Dio();

    final fileName = 'img_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final file = await MultipartFile.fromFile(image.path, filename: fileName);

    final formData = FormData.fromMap({
      "file": file,
      "upload_preset": uploadPreset,
    });

    try {
      final response = await dio.post(
        "https://api.cloudinary.com/v1_1/$cloudName/image/upload",
        data: formData,
      );

      if (response.statusCode == 200) {
        return response.data['secure_url'];
      } else {
        throw Exception("Cloudinary upload failed: ${response.statusCode}");
      }
    } catch (e) {
      throw Exception("Error uploading to Cloudinary: $e");
    }
  }
}
