import 'package:flutter/material.dart';
import '../../models/product_model.dart';
import '../../core/services/cloudinary_service.dart';
import '../widgets/media_upload_box.dart';

class AddEditProductDialog extends StatefulWidget {
  final ProductModel? product;
  final List<String> categories;

  const AddEditProductDialog({
    super.key,
    this.product,
    required this.categories,
  });

  @override
  State<AddEditProductDialog> createState() => _AddEditProductDialogState();
}

class _AddEditProductDialogState extends State<AddEditProductDialog> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _titleController;
  late TextEditingController _priceController;
  late TextEditingController _originalPriceController;
  late TextEditingController _stockController;
  late TextEditingController _imageUrlController;
  late TextEditingController _videoUrlController;
  late TextEditingController _colorsController;
  late TextEditingController _sizesController;
  late TextEditingController _descriptionController;

  late String _selectedCategory;
  bool _isTrending = false;
  bool _isNew = false;

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    _titleController = TextEditingController(text: p?.title ?? '');
    _priceController = TextEditingController(text: p?.price.toString() ?? '');
    _originalPriceController = TextEditingController(text: p?.originalPrice?.toString() ?? '');
    _stockController = TextEditingController(text: p?.stock.toString() ?? '20');
    _imageUrlController = TextEditingController(text: p?.images.isNotEmpty == true ? p!.images.first : '');
    _videoUrlController = TextEditingController(text: p?.videoUrl ?? '');
    _colorsController = TextEditingController(text: p?.colors.join(', ') ?? 'Black, Silver');
    _sizesController = TextEditingController(text: p?.sizes.join(', ') ?? 'M, L, XL');
    _descriptionController = TextEditingController(
        text: p?.description ?? 'উচ্চমানের অরিজিনাল প্রডাক্ট। দ্রুত হোম ডেলিভারি ও ওয়াটারপ্রুফ সুবিধা সহ।');

    _selectedCategory = widget.categories.contains(p?.category)
        ? p!.category
        : (widget.categories.isNotEmpty ? widget.categories.first : 'Electronics');
    _isTrending = p?.isTrending ?? true;
    _isNew = p?.isNew ?? false;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _priceController.dispose();
    _originalPriceController.dispose();
    _stockController.dispose();
    _imageUrlController.dispose();
    _videoUrlController.dispose();
    _colorsController.dispose();
    _sizesController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.product != null;
    final screenHeight = MediaQuery.of(context).size.height;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 600,
        height: screenHeight * 0.85,
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Top Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    isEditing ? 'পণ্য এডিট করুন' : 'নতুন পণ্য যোগ করুন',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const Divider(),
            const SizedBox(height: 8),

            // Scrollable Form Body
            Expanded(
              child: SingleChildScrollView(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title
                      TextFormField(
                        controller: _titleController,
                        decoration: const InputDecoration(labelText: 'পণ্যের নাম *'),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'পণ্যের নাম দিন' : null,
                      ),
                      const SizedBox(height: 12),

                      // Category & Stock
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              isExpanded: true,
                              value: widget.categories.contains(_selectedCategory) ? _selectedCategory : widget.categories.first,
                              decoration: const InputDecoration(labelText: 'ক্যাটাগরি'),
                              items: widget.categories.map((c) {
                                return DropdownMenuItem(
                                  value: c,
                                  child: Text(c, overflow: TextOverflow.ellipsis),
                                );
                              }).toList(),
                              onChanged: (val) {
                                if (val != null) setState(() => _selectedCategory = val);
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _stockController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(labelText: 'স্টক পরিমাণ *'),
                              validator: (v) => (v == null || v.isEmpty) ? 'স্টক দিন' : null,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Price & Original Price
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _priceController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(labelText: 'বিক্রি মূল্য (৳) *'),
                              validator: (v) => (v == null || v.isEmpty) ? 'মূল্য দিন' : null,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _originalPriceController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(labelText: 'মূল দাম (ডিসকাউন্টের জন্য)'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Media Upload Box for Product Photo
                      MediaUploadBox(
                        title: 'পণ্যের ছবি আপলোড (Product Asset Upload)',
                        hintText: 'Drag and Drop product photo or tap to Browse',
                        currentMediaUrl: _imageUrlController.text.isNotEmpty ? _imageUrlController.text : null,
                        onMediaSelected: (path) {
                          setState(() {
                            _imageUrlController.text = path;
                          });
                        },
                        onMediaRemoved: () {
                          setState(() {
                            _imageUrlController.text = '';
                          });
                        },
                      ),
                      const SizedBox(height: 12),

                      // Video URL
                      TextFormField(
                        controller: _videoUrlController,
                        decoration: const InputDecoration(
                          labelText: 'ভিডিও URL (Cloudinary / MP4 Video)',
                          hintText: 'https://...',
                          suffixIcon: Icon(Icons.video_library_outlined),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Colors & Sizes
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _colorsController,
                              decoration: const InputDecoration(labelText: 'কালার (Comma separated)'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _sizesController,
                              decoration: const InputDecoration(labelText: 'সাইজ (Comma separated)'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Description
                      TextFormField(
                        controller: _descriptionController,
                        maxLines: 3,
                        decoration: const InputDecoration(labelText: 'পণ্যের বিবরণ (Description)'),
                      ),
                      const SizedBox(height: 12),

                      // Checkboxes Wrap
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Checkbox(
                                value: _isTrending,
                                onChanged: (v) => setState(() => _isTrending = v ?? false),
                              ),
                              const Text('ট্রেন্ডিং ডিল'),
                            ],
                          ),
                          const SizedBox(width: 16),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Checkbox(
                                value: _isNew,
                                onChanged: (v) => setState(() => _isNew = v ?? false),
                              ),
                              const Text('নতুন অ্যারাইভাল'),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 8),

            // Sticky Fixed Submit Button Container at Bottom
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('বাতিল'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.check_circle_outline),
                    label: Text(
                      isEditing ? 'আপডেট করুন (Save Changes)' : 'পণ্য যোগ করুন (Submit Product)',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    onPressed: _saveProduct,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _saveProduct() {
    if (!_formKey.currentState!.validate()) return;

    final id = widget.product?.id ?? DateTime.now().millisecondsSinceEpoch.toString();
    final imgUrl = CloudinaryService.getOptimizedImageUrl(_imageUrlController.text.trim());
    final colors = _colorsController.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    final sizes = _sizesController.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();

    final newProd = ProductModel(
      id: id,
      title: _titleController.text.trim(),
      price: double.tryParse(_priceController.text.trim()) ?? 0,
      originalPrice: double.tryParse(_originalPriceController.text.trim()),
      rating: widget.product?.rating ?? 4.8,
      reviewCount: widget.product?.reviewCount ?? 12,
      images: [imgUrl.isNotEmpty ? imgUrl : 'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=800'],
      videoUrl: _videoUrlController.text.trim().isNotEmpty ? _videoUrlController.text.trim() : null,
      category: _selectedCategory,
      colors: colors.isNotEmpty ? colors : ['Standard'],
      sizes: sizes.isNotEmpty ? sizes : ['Standard'],
      description: _descriptionController.text.trim(),
      specifications: widget.product?.specifications ?? {'Warranty': '1 Year Official'},
      isTrending: _isTrending,
      isNew: _isNew,
      stock: int.tryParse(_stockController.text.trim()) ?? 20,
    );

    Navigator.of(context).pop(newProd);
  }
}
