import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../data/models/image_model.dart';
import '../../../../providers/business_provider.dart';
import '../../../../providers/image_provider.dart' as app_img;

class ImagesView extends StatefulWidget {
  const ImagesView({super.key});

  @override
  State<ImagesView> createState() => _ImagesViewState();
}

class _ImagesViewState extends State<ImagesView> {
  bool _isInit = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInit) {
      context.read<app_img.ImageProvider>().loadImages();
      _isInit = true;
    }
  }

  Future<void> _pickImages(String type) async {
    final businessId = context.read<BusinessProvider>().business?.id;
    if (businessId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please save your Profile first')),
      );
      return;
    }

    final provider = context.read<app_img.ImageProvider>();
    final currentList = type == 'normal'
        ? provider.businessImages
        : provider.bannerImages;
    final currentCount = currentList.length;
    final maxAllowed = 10 - currentCount;

    if (maxAllowed <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Maximum 10 $type images allowed')),
      );
      return;
    }

    final picker = ImagePicker();
    final List<XFile> picked = await picker.pickMultiImage();

    if (picked.isEmpty) return;

    List<XFile> toUpload = picked;
    if (picked.length > maxAllowed) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Only uploading first $maxAllowed images to keep under max 10',
          ),
        ),
      );
      toUpload = picked.take(maxAllowed).toList();
    }

    try {
      await provider.uploadImages(toUpload, type);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Upload failed: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<app_img.ImageProvider>();

    return SingleChildScrollView(
      padding: EdgeInsets.all(
        MediaQuery.of(context).size.width < 600 ? 16 : 32,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ImageSection(
            title: 'Business Images',
            images: provider.businessImages,
            onUpload: () => _pickImages('normal'),
            isLoading: provider.isLoading,
            onDelete: (id) => provider.deleteImage(id),
            onReorder: (oldIdx, newIdx) =>
                provider.reorderLocal('normal', oldIdx, newIdx),
          ),
          const SizedBox(height: 48),
          _ImageSection(
            title: 'Banner Banners',
            images: provider.bannerImages,
            onUpload: () => _pickImages('banner'),
            isLoading: provider.isLoading,
            onDelete: (id) => provider.deleteImage(id),
            onReorder: (oldIdx, newIdx) =>
                provider.reorderLocal('banner', oldIdx, newIdx),
          ),

          const Divider(height: 64),
          Text(
            'System Gallery (Provided Assets)',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 120,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: const [
                _AssetImg('saloon.png'),
                _AssetImg('spa.png'),
                _AssetImg('clinics.png'),
                _AssetImg('dermitologist.png'),
                _AssetImg('homeBanner.png'),
                _AssetImg('referal.png'),
                _AssetImg('adswithus.png'),
                _AssetImg('goldthemereferal.png'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ImageSection extends StatelessWidget {
  final String title;
  final List<BusinessImage> images;
  final VoidCallback onUpload;
  final bool isLoading;
  final Function(String) onDelete;
  final Function(int, int) onReorder;

  const _ImageSection({
    required this.title,
    required this.images,
    required this.onUpload,
    required this.isLoading,
    required this.onDelete,
    required this.onReorder,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: Theme.of(context).textTheme.headlineMedium),
            ElevatedButton.icon(
              onPressed: isLoading || images.length >= 10 ? null : onUpload,
              icon: const Icon(Icons.upload),
              label: const Text('Upload Images'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Images uploaded: ${images.length} / 10',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 16),

        if (images.isEmpty && !isLoading)
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: const Center(
              child: Text(
                'No images uploaded in this category',
                style: TextStyle(color: Colors.grey),
              ),
            ),
          ),

        if (images.isNotEmpty)
          ReorderableListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: images.length,
            onReorder: onReorder,
            itemBuilder: (context, index) {
              final img = images[index];
              return Card(
                key: ValueKey(img.id),
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(8),
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: Image.network(
                      img.imageUrl.startsWith('http')
                          ? img.imageUrl
                          : '${AppConstants.mediaBaseUrl}${img.imageUrl}',
                      width: 80,
                      height: 80,
                      fit: BoxFit.cover,
                      errorBuilder: (ctx, err, trace) => Container(
                        width: 80,
                        height: 80,
                        color: Colors.grey.shade200,
                        child: const Icon(
                          Icons.broken_image,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                  ),
                  title: Text('Image ${index + 1}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => onDelete(img.id),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}

class _AssetImg extends StatelessWidget {
  final String name;
  const _AssetImg(this.name);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 16),
      width: 120,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.asset('assets/images/$name', fit: BoxFit.cover),
      ),
    );
  }
}
