// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';

// import '../models/asset_model.dart';
// import '../services/asset_service.dart';

// class AssetFormPage extends StatefulWidget {
//   final String? assetId;

//   const AssetFormPage({super.key, this.assetId});

//   @override
//   State<AssetFormPage> createState() => _AssetFormPageState();
// }

// class _AssetFormPageState extends State<AssetFormPage> {
//   static const _primaryColor = Color(0xFF3157D5);
//   static const _surfaceColor = Color(0xFFF7F9FC);
//   static const _borderColor = Color(0xFFD5DCE8);
//   static const _textPrimary = Color(0xFF172033);
//   static const _textMuted = Color(0xFF64748B);
//   static const List<String> _categories = ['Consumable', 'Non-Consumable'];

//   final _formKey = GlobalKey<FormState>();
//   final _nameController = TextEditingController();
//   final _stockController = TextEditingController();
//   final AssetService _service = AssetService();

//   String _selectedCategory = 'Consumable';
//   bool _isLoadingDetail = false;
//   bool _isSaving = false;
//   String? _loadError;

//   bool get _isEdit => widget.assetId != null;

//   @override
//   void initState() {
//     super.initState();
//     if (_isEdit) {
//       _loadAssetDetail();
//     } else {
//       _stockController.text = '0';
//     }
//   }

//   @override
//   void dispose() {
//     _nameController.dispose();
//     _stockController.dispose();
//     _service.close();
//     super.dispose();
//   }

//   Future<void> _loadAssetDetail() async {
//     setState(() {
//       _isLoadingDetail = true;
//       _loadError = null;
//     });

//     try {
//       final Asset asset = await _service.getAssetById(widget.assetId!);
//       if (!mounted) return;

//       _nameController.text = asset.assetName;
//       _stockController.text = asset.stockQuantity.toString();
//       _selectedCategory = _categories.firstWhere(
//         (c) => c.toLowerCase() == asset.category.toLowerCase(),
//         orElse: () => 'Consumable',
//       );

//       setState(() => _isLoadingDetail = false);
//     } catch (e) {
//       if (!mounted) return;
//       setState(() {
//         _loadError = e.toString();
//         _isLoadingDetail = false;
//       });
//     }
//   }

//   void _adjustStock(int delta) {
//     if (_isSaving) return;
//     final current = int.tryParse(_stockController.text.trim()) ?? 0;
//     final next = (current + delta).clamp(0, 999999999);
//     _stockController.text = next.toString();
//     setState(() {});
//   }

//   Future<void> _saveAsset() async {
//     if (_isSaving) return;
//     FocusScope.of(context).unfocus();

//     if (!_formKey.currentState!.validate()) return;

//     final stock = int.tryParse(_stockController.text.trim());
//     if (stock == null || stock < 0) return;

//     setState(() => _isSaving = true);

//     try {
//       final name = _nameController.text.trim();
//       if (_isEdit) {
//         await _service.updateAsset(
//           id: widget.assetId!,
//           assetName: name,
//           stockQuantity: stock,
//           category: _selectedCategory,
//         );
//       } else {
//         await _service.createAsset(
//           assetName: name,
//           stockQuantity: stock,
//           category: _selectedCategory,
//         );
//       } 

//       if (!mounted) return;
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text(
//             _isEdit
//                 ? 'Aset berhasil diperbarui.'
//                 : 'Aset berhasil ditambahkan.',
//           ),
//           backgroundColor: const Color(0xFF15966A),
//         ),
//       );
//       Navigator.pop(context, true);
//     } catch (e) {
//       if (!mounted) return;
//       setState(() => _isSaving = false);
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text(e.toString()),
//           backgroundColor: const Color(0xFFD64545),
//         ),
//       );
//     }
//   }

//   InputDecoration _inputDecoration({
//     required String hintText,
//     required IconData prefixIcon,
//   }) {
//     return InputDecoration(
//       hintText: hintText,
//       hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
//       prefixIcon: Icon(prefixIcon, color: _textMuted, size: 20),
//       filled: true,
//       fillColor: Colors.white,
//       contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
//       border: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(12),
//         borderSide: const BorderSide(color: _borderColor),
//       ),
//       enabledBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(12),
//         borderSide: const BorderSide(color: _borderColor),
//       ),
//       focusedBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(12),
//         borderSide: const BorderSide(color: _primaryColor, width: 1.6),
//       ),
//       errorBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(12),
//         borderSide: const BorderSide(color: Color(0xFFD64545)),
//       ),
//       focusedErrorBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(12),
//         borderSide: const BorderSide(color: Color(0xFFD64545), width: 1.6),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return PopScope(
//       canPop: !_isSaving,
//       child: Scaffold(
//         backgroundColor: _surfaceColor,
//         appBar: AppBar(
//           backgroundColor: Colors.white,
//           surfaceTintColor: Colors.white,
//           elevation: 0,
//           bottom: PreferredSize(
//             preferredSize: const Size.fromHeight(1),
//             child: Container(height: 1, color: const Color(0xFFE4E9F2)),
//           ),
//           title: Text(
//             _isEdit ? 'Ubah Aset' : 'Tambah Aset',
//             style: const TextStyle(
//               fontSize: 18,
//               fontWeight: FontWeight.w700,
//               color: _textPrimary,
//             ),
//           ),
//           leading: IconButton(
//             tooltip: 'Kembali',
//             onPressed: _isSaving ? null : () => Navigator.pop(context, false),
//             icon: const Icon(Icons.arrow_back_rounded, color: _textPrimary),
//           ),
//         ),
//         body: SafeArea(
//           child:
//               _isLoadingDetail
//                   ? const Center(
//                     child: CircularProgressIndicator(color: _primaryColor),
//                   )
//                   : _loadError != null
//                   ? _buildLoadError()
//                   : _buildForm(),
//         ),
//       ),
//     );
//   }

//   Widget _buildLoadError() {
//     return Center(
//       child: Padding(
//         padding: const EdgeInsets.all(24),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             const Icon(Icons.error_outline, size: 46, color: Color(0xFFD64545)),
//             const SizedBox(height: 12),
//             const Text(
//               'Detail aset gagal dimuat',
//               style: TextStyle(
//                 fontSize: 17,
//                 fontWeight: FontWeight.w700,
//                 color: _textPrimary,
//               ),
//             ),
//             const SizedBox(height: 6),
//             Text(
//               _loadError!,
//               textAlign: TextAlign.center,
//               style: const TextStyle(color: _textMuted),
//             ),
//             const SizedBox(height: 16),
//             FilledButton.icon(
//               onPressed: _loadAssetDetail,
//               style: FilledButton.styleFrom(backgroundColor: _primaryColor),
//               icon: const Icon(Icons.refresh),
//               label: const Text('Coba Lagi'),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildForm() {
//     return Form(
//       key: _formKey,
//       child: ListView(
//         padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
//         children: [
//           Container(
//             padding: const EdgeInsets.all(18),
//             decoration: BoxDecoration(
//               color: Colors.white,
//               borderRadius: BorderRadius.circular(16),
//               border: Border.all(color: const Color(0xFFE4E9F2)),
//             ),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 const Text(
//                   'Informasi Aset',
//                   style: TextStyle(
//                     fontSize: 15,
//                     fontWeight: FontWeight.w700,
//                     color: _textPrimary,
//                   ),
//                 ),
//                 const SizedBox(height: 4),
//                 Text(
//                   _isEdit
//                       ? 'Perbarui data aset yang tersimpan di server.'
//                       : 'Isi data aset baru untuk disimpan ke daftar.',
//                   style: const TextStyle(fontSize: 12.5, color: _textMuted),
//                 ),
//                 const SizedBox(height: 20),

//                 const _FieldLabel(
//                   title: 'Nama Aset',
//                 ),
//                 const SizedBox(height: 8),
//                 TextFormField(
//                   controller: _nameController,
//                   enabled: !_isSaving,
//                   textCapitalization: TextCapitalization.words,
//                   textInputAction: TextInputAction.next,
//                   decoration: _inputDecoration(
//                     hintText: 'Masukkan nama aset',
//                     prefixIcon: Icons.inventory_2_outlined,
//                   ),
//                   validator: (value) {
//                     if (value == null || value.trim().isEmpty) {
//                       return 'Nama aset wajib diisi.';
//                     }
//                     return null;
//                   },
//                 ),
//                 const SizedBox(height: 20),

//                 const _FieldLabel(
//                   title: 'Stok',
//                 ),
//                 const SizedBox(height: 8),
//                 Row(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Expanded(
//                       child: TextFormField(
//                         controller: _stockController,
//                         enabled: !_isSaving,
//                         keyboardType: TextInputType.number,
//                         inputFormatters: [
//                           FilteringTextInputFormatter.digitsOnly,
//                         ],
//                         textInputAction: TextInputAction.done,
//                         decoration: _inputDecoration(
//                           hintText: '0',
//                           prefixIcon: Icons.numbers_rounded,
//                         ),
//                         validator: (value) {
//                           if (value == null || value.trim().isEmpty) {
//                             return 'Stok wajib diisi.';
//                           }
//                           final number = int.tryParse(value.trim());
//                           if (number == null || number < 0) {
//                             return 'Stok minimal 0.';
//                           }
//                           return null;
//                         },
//                       ),
//                     ),
//                     const SizedBox(width: 8),
//                     _StepperButton(
//                       icon: Icons.remove_rounded,
//                       onPressed: _isSaving ? null : () => _adjustStock(-1),
//                     ),
//                     const SizedBox(width: 6),
//                     _StepperButton(
//                       icon: Icons.add_rounded,
//                       onPressed: _isSaving ? null : () => _adjustStock(1),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 20),

//                 const _FieldLabel(
//                   title: 'Kategori',
//                 ),
//                 const SizedBox(height: 8),
//                 DropdownButtonFormField<String>(
//                   key: ValueKey(_selectedCategory),
//                   value: _selectedCategory,
//                   decoration: _inputDecoration(
//                     hintText: 'Pilih kategori',
//                     prefixIcon: Icons.category_outlined,
//                   ),
//                   items:
//                       _categories
//                           .map(
//                             (category) => DropdownMenuItem(
//                               value: category,
//                               child: Text(category),
//                             ),
//                           )
//                           .toList(),
//                   onChanged:
//                       _isSaving
//                           ? null
//                           : (value) {
//                             if (value != null) {
//                               setState(() => _selectedCategory = value);
//                             }
//                           },
//                 ),
//               ],
//             ),
//           ),
//           const SizedBox(height: 20),
//           SizedBox(
//             height: 48,
//             child: FilledButton.icon(
//               onPressed: _isSaving ? null : _saveAsset,
//               style: FilledButton.styleFrom(
//                 backgroundColor: _primaryColor,
//                 disabledBackgroundColor: _primaryColor.withValues(alpha: 0.5),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//               ),
//               icon:
//                   _isSaving
//                       ? const SizedBox(
//                         height: 18,
//                         width: 18,
//                         child: CircularProgressIndicator(
//                           strokeWidth: 2.2,
//                           color: Colors.white,
//                         ),
//                       )
//                       : const Icon(Icons.save_outlined, size: 19),
//               label: Text(
//                 _isSaving
//                     ? 'Menyimpan...'
//                     : (_isEdit ? 'Simpan Perubahan' : 'Simpan Aset'),
//                 style: const TextStyle(fontWeight: FontWeight.w700),
//               ),
//             ),
//           ),
//           const SizedBox(height: 10),
//           SizedBox(
//             height: 46,
//             child: OutlinedButton(
//               onPressed: _isSaving ? null : () => Navigator.pop(context, false),
//               style: OutlinedButton.styleFrom(
//                 foregroundColor: _textPrimary,
//                 side: const BorderSide(color: _borderColor),
//                 backgroundColor: Colors.white,
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//               ),
//               child: const Text(
//                 'Batal',
//                 style: TextStyle(fontWeight: FontWeight.w600),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _StepperButton extends StatelessWidget {
//   final IconData icon;
//   final VoidCallback? onPressed;

//   const _StepperButton({required this.icon, required this.onPressed});

//   @override
//   Widget build(BuildContext context) {
//     return SizedBox(
//       width: 48,
//       height: 50,
//       child: OutlinedButton(
//         onPressed: onPressed,
//         style: OutlinedButton.styleFrom(
//           padding: EdgeInsets.zero,
//           foregroundColor: const Color(0xFF172033),
//           backgroundColor: Colors.white,
//           side: const BorderSide(color: Color(0xFFD5DCE8)),
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(12),
//           ),
//         ),
//         child: Icon(icon, size: 20),
//       ),
//     );
//   }
// }

// class _FieldLabel extends StatelessWidget {
//   final String title;

//   const _FieldLabel({required this.title});

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           title,
//           style: const TextStyle(
//             fontWeight: FontWeight.w700,
//             fontSize: 13.5,
//             color: Color(0xFF172033),
//           ),
//         ),
//       ],
//     );
//   }
// }
