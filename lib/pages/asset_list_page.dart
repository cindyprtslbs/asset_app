// import 'package:flutter/material.dart';

// import '../models/asset_model.dart';
// import '../services/asset_service.dart';
// import '../widgets/asset_card.dart';
// import 'asset_form_page.dart';

// class AssetListPage extends StatefulWidget {
//   const AssetListPage({super.key});

//   @override
//   State<AssetListPage> createState() => _AssetListPageState();
// }

// class _AssetListPageState extends State<AssetListPage> {
//   static const _primaryColor = Color(0xFF3157D5);
//   static const _surfaceColor = Color(0xFFF7F9FC);
//   static const _borderColor = Color(0xFFE4E9F2);
//   static const _textPrimary = Color(0xFF172033);
//   static const _textMuted = Color(0xFF64748B);

//   final AssetService _service = AssetService();
//   final TextEditingController _searchController = TextEditingController();

//   List<Asset> _assets = [];
//   bool _isLoading = true;
//   bool _isDeleting = false;
//   String? _errorMessage;
//   String _keyword = '';

//   @override
//   void initState() {
//     super.initState();
//     _loadAssets();
//   }

//   @override
//   void dispose() {
//     _searchController.dispose();
//     _service.close();
//     super.dispose();
//   }

//   Future<void> _loadAssets() async {
//     setState(() {
//       _isLoading = true;
//       _errorMessage = null;
//     });

//     try {
//       final result = await _service.getAssets();
//       if (!mounted) return;
//       setState(() {
//         _assets = result;
//         _isLoading = false;
//       });
//     } catch (e) {
//       if (!mounted) return;
//       setState(() {
//         _errorMessage = e.toString();
//         _isLoading = false;
//       });
//     }
//   }

//   Future<void> _openForm({String? assetId}) async {
//     final changed = await Navigator.push<bool>(
//       context,
//       MaterialPageRoute(builder: (_) => AssetFormPage(assetId: assetId)),
//     );

//     if (changed == true && mounted) {
//       await _loadAssets();
//     }
//   }

//   Future<void> _confirmDelete(Asset asset) async {
//     if (_isDeleting) return;

//     final confirmed = await showDialog<bool>(
//       context: context,
//       builder:
//           (dialogContext) => AlertDialog(
//             backgroundColor: Colors.white,
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(16),
//             ),
//             title: const Text(
//               'Hapus aset?',
//               style: TextStyle(
//                 fontWeight: FontWeight.w700,
//                 color: _textPrimary,
//               ),
//             ),
//             content: Text(
//               'Data "${asset.assetName}" akan dihapus. Tindakan ini tidak dapat dibatalkan.',
//               style: const TextStyle(color: _textMuted, height: 1.4),
//             ),
//             actions: [
//               TextButton(
//                 onPressed: () => Navigator.pop(dialogContext, false),
//                 child: const Text('Batal', style: TextStyle(color: _textMuted)),
//               ),
//               FilledButton(
//                 style: FilledButton.styleFrom(
//                   backgroundColor: const Color(0xFFD64545),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(10),
//                   ),
//                 ),
//                 onPressed: () => Navigator.pop(dialogContext, true),
//                 child: const Text('Ya, hapus'),
//               ),
//             ],
//           ),
//     );

//     if (confirmed != true || !mounted) return;

//     setState(() => _isDeleting = true);
//     try {
//       await _service.deleteAsset(asset.id);
//       if (!mounted) return;
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('"${asset.assetName}" berhasil dihapus.'),
//           backgroundColor: const Color(0xFF15966A),
//         ),
//       );
//       await _loadAssets();
//     } catch (e) {
//       if (!mounted) return;
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text(e.toString()),
//           backgroundColor: const Color(0xFFD64545),
//         ),
//       );
//     } finally {
//       if (mounted) {
//         setState(() => _isDeleting = false);
//       }
//     }
//   }

//   List<Asset> get _filteredAssets {
//     final keyword = _keyword.trim().toLowerCase();
//     if (keyword.isEmpty) return _assets;
//     return _assets
//         .where((asset) => asset.assetName.toLowerCase().contains(keyword))
//         .toList();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final filtered = _filteredAssets;

//     return Scaffold(
//       backgroundColor: _surfaceColor,
//       appBar: AppBar(
//         backgroundColor: Colors.white,
//         surfaceTintColor: Colors.white,
//         elevation: 0,
//         bottom: PreferredSize(
//           preferredSize: const Size.fromHeight(1),
//           child: Container(height: 1, color: _borderColor),
//         ),
//         titleSpacing: 16,
//         title: const Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               'Daftar Aset',
//               style: TextStyle(
//                 fontSize: 18,
//                 fontWeight: FontWeight.w700,
//                 color: _textPrimary,
//               ),
//             ),
//             Text(
//               'Manajemen inventaris perusahaan',
//               style: TextStyle(
//                 fontSize: 12,
//                 fontWeight: FontWeight.w400,
//                 color: _textMuted,
//               ),
//             ),
//           ],
//         ),
//         actions: [
//           IconButton(
//             tooltip: 'Muat ulang',
//             onPressed: _isLoading ? null : _loadAssets,
//             icon: const Icon(Icons.refresh_rounded, color: _textPrimary),
//           ),
//           const SizedBox(width: 4),
//         ],
//       ),
//       floatingActionButton: FloatingActionButton(
//         tooltip: 'Tambah Aset',
//         onPressed: () => _openForm(),
//         backgroundColor: _primaryColor,
//         foregroundColor: Colors.white,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//         child: const Icon(Icons.add_rounded, size: 26),
//       ),
//       body: SafeArea(
//         child: Column(
//           children: [
//             Container(
//               color: Colors.white,
//               padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
//               child: TextField(
//                 controller: _searchController,
//                 onChanged: (value) => setState(() => _keyword = value),
//                 decoration: InputDecoration(
//                   hintText: 'Cari nama aset...',
//                   hintStyle: const TextStyle(
//                     color: Color(0xFF94A3B8),
//                     fontSize: 14,
//                   ),
//                   prefixIcon: const Icon(
//                     Icons.search_rounded,
//                     color: _textMuted,
//                     size: 20,
//                   ),
//                   suffixIcon:
//                       _keyword.isEmpty
//                           ? null
//                           : IconButton(
//                             onPressed: () {
//                               _searchController.clear();
//                               setState(() => _keyword = '');
//                             },
//                             icon: const Icon(
//                               Icons.close_rounded,
//                               color: _textMuted,
//                               size: 19,
//                             ),
//                           ),
//                   filled: true,
//                   fillColor: _surfaceColor,
//                   isDense: true,
//                   contentPadding: const EdgeInsets.symmetric(
//                     horizontal: 14,
//                     vertical: 12,
//                   ),
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(12),
//                     borderSide: const BorderSide(color: Color(0xFFD5DCE8)),
//                   ),
//                   enabledBorder: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(12),
//                     borderSide: const BorderSide(color: Color(0xFFD5DCE8)),
//                   ),
//                   focusedBorder: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(12),
//                     borderSide: const BorderSide(
//                       color: _primaryColor,
//                       width: 1.5,
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//             const Divider(height: 1, color: _borderColor),
//             Expanded(child: _buildContent(filtered)),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildContent(List<Asset> filtered) {
//     if (_isLoading) {
//       return const Center(
//         child: CircularProgressIndicator(color: _primaryColor),
//       );
//     }

//     if (_errorMessage != null) {
//       return Center(
//         child: Padding(
//           padding: const EdgeInsets.all(24),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               const Icon(
//                 Icons.cloud_off_outlined,
//                 size: 48,
//                 color: Color(0xFF94A3B8),
//               ),
//               const SizedBox(height: 12),
//               const Text(
//                 'Gagal memuat data',
//                 style: TextStyle(
//                   fontSize: 17,
//                   fontWeight: FontWeight.w700,
//                   color: _textPrimary,
//                 ),
//               ),
//               const SizedBox(height: 6),
//               Text(
//                 _errorMessage!,
//                 textAlign: TextAlign.center,
//                 style: const TextStyle(color: _textMuted),
//               ),
//               const SizedBox(height: 16),
//               FilledButton.icon(
//                 onPressed: _loadAssets,
//                 style: FilledButton.styleFrom(backgroundColor: _primaryColor),
//                 icon: const Icon(Icons.refresh_rounded),
//                 label: const Text('Coba Lagi'),
//               ),
//             ],
//           ),
//         ),
//       );
//     }

//     if (_assets.isEmpty) {
//       return RefreshIndicator(
//         color: _primaryColor,
//         onRefresh: _loadAssets,
//         child: ListView(
//           physics: const AlwaysScrollableScrollPhysics(),
//           children: const [
//             SizedBox(height: 84),
//             _EmptyState(
//               title: 'Belum ada aset',
//               description:
//                   'Tekan tombol + di kanan bawah untuk menambah aset baru.',
//               icon: Icons.inventory_2_outlined,
//             ),
//           ],
//         ),
//       );
//     }

//     if (filtered.isEmpty) {
//       return RefreshIndicator(
//         color: _primaryColor,
//         onRefresh: _loadAssets,
//         child: ListView(
//           physics: const AlwaysScrollableScrollPhysics(),
//           children: const [
//             SizedBox(height: 72),
//             _EmptyState(
//               title: 'Aset tidak ditemukan',
//               description: 'Coba ubah kata kunci pencarian.',
//               icon: Icons.search_off_rounded,
//             ),
//           ],
//         ),
//       );
//     }

//     return RefreshIndicator(
//       color: _primaryColor,
//       onRefresh: _loadAssets,
//       child: ListView.builder(
//         padding: const EdgeInsets.fromLTRB(16, 14, 16, 96),
//         physics: const AlwaysScrollableScrollPhysics(),
//         itemCount: filtered.length,
//         itemBuilder: (context, index) {
//           final asset = filtered[index];
//           return AssetCard(
//             asset: asset,
//             onEdit: () => _openForm(assetId: asset.id),
//             onDelete: () => _confirmDelete(asset),
//           );
//         },
//       ),
//     );
//   }
// }

// class _EmptyState extends StatelessWidget {
//   final String title;
//   final String description;
//   final IconData icon;

//   const _EmptyState({
//     required this.title,
//     required this.description,
//     required this.icon,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.all(24),
//       child: Column(
//         children: [
//           Icon(icon, size: 48, color: const Color(0xFF94A3B8)),
//           const SizedBox(height: 12),
//           Text(
//             title,
//             style: const TextStyle(
//               fontSize: 17,
//               fontWeight: FontWeight.w700,
//               color: Color(0xFF172033),
//             ),
//           ),
//           const SizedBox(height: 6),
//           Text(
//             description,
//             textAlign: TextAlign.center,
//             style: const TextStyle(color: Color(0xFF64748B)),
//           ),
//         ],
//       ),
//     );
//   }
// }
