import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

enum NativePickSource { gallery, camera }

class ProfileWidget extends StatelessWidget {
  final void Function(NativePickSource source) onChosePictureClicked;

  const ProfileWidget({super.key, required this.onChosePictureClicked});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 160,
      width: MediaQuery.sizeOf(context).width,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Align(
              alignment: Alignment.topLeft,
              child: Text(
                'Chose profile picture',
                style: TextStyle(fontSize: 18),
              ),
            ),
            SizedBox(height: 12.r),
            Row(
              children: [
                Column(
                  children: [
                    IconButton(
                      onPressed: () =>
                          onChosePictureClicked(NativePickSource.gallery),
                      icon: Icon(Icons.photo, size: 32.r),
                    ),
                    const Text('Gallery'),
                  ],
                ),
                SizedBox(width: 46.r),
                Column(
                  children: [
                    IconButton(
                      onPressed: () =>
                          onChosePictureClicked(NativePickSource.camera),
                      icon: Icon(Icons.camera_alt, size: 32.r),
                    ),
                    const Text('Camera'),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
