import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lala/core/constants/app_assets.dart';
import 'package:lala/core/constants/app_colors.dart';
import 'package:lala/core/models/chat_item_model.dart';
import 'package:lala/presentation/features/parent/taps/chat_detail_view.dart';
import 'package:lala/presentation/widgets/common/common_message_bar.dart';
import 'package:lala/presentation/widgets/common/custom_button.dart';
import 'package:lala/presentation/widgets/common/custom_text_filed.dart';

class TeacherMessageView extends StatefulWidget {
  const TeacherMessageView({super.key});

  @override
  State<TeacherMessageView> createState() => _TeacherMessageViewState();
}

class _TeacherMessageViewState extends State<TeacherMessageView> {
  ChatCategory _selectedCategory = ChatCategory.all;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  static const List<ChatItemModel> _chats = [
    ChatItemModel(
      id: 'tc1',
      studentIndex: 0,
      title: 'Ayşe Yılmaz (Zeynep Velisi)',
      subtitle: '4-A Sınıfı Velisi',
      lastMessage: 'Hocam, ödev konusunu anlayamadık tekrar eder misiniz?',
      time: '14:32',
      category: ChatCategory.teachers,
      unreadCount: 2,
      isOnline: true,
    ),
    ChatItemModel(
      id: 'tc2',
      studentIndex: 0,
      title: '4-A Sınıfı Veli Grubu',
      subtitle: '24 Üye · Canan Arslan',
      lastMessage: 'Cuma günkü müze gezimizin duyurusunu okuyabilirsiniz.',
      time: '11:15',
      category: ChatCategory.groups,
      unreadCount: 0,
      isOnline: true,
    ),
    ChatItemModel(
      id: 'tc3',
      studentIndex: 1,
      title: 'Mehmet Demir (Ahmet Velisi)',
      subtitle: '2-B Sınıfı Velisi',
      lastMessage: 'Görüşme saatiniz ne zamandı hocam?',
      time: 'Dün',
      category: ChatCategory.teachers,
      unreadCount: 0,
      isOnline: false,
    ),
    ChatItemModel(
      id: 'tc4',
      studentIndex: 0,
      title: 'Atatürk İlkokulu Müdürü',
      subtitle: 'Okul Yönetimi Duyurusu',
      lastMessage: 'Sayın öğretmenlerimiz, kurul toplantımız yarın saat 15:30dadır.',
      time: '20 Kas',
      category: ChatCategory.announcements,
      unreadCount: 1,
      isOnline: false,
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ChatItemModel> get _filteredChats {
    return _chats.where((chat) {
      final matchesCategory = _selectedCategory == ChatCategory.all ||
          chat.category == _selectedCategory;
      final matchesSearch = _searchQuery.isEmpty ||
          chat.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          chat.subtitle.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          chat.lastMessage.toLowerCase().contains(_searchQuery.toLowerCase());

      return matchesCategory && matchesSearch;
    }).toList();
  }

  void _showStartChatBottomSheet(BuildContext context) {
    CommonMessageBar.showError(
      context,
      'Yeni mesaj başlatmak için veli rehberi açılıyor...',
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredChats;

    return Scaffold(
      backgroundColor: AppColors.scaffoldColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Başlık & Yeni Mesaj Butonu
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'İletişim & Mesajlar',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'Sora',
                        color: Colors.black87,
                      ),
                    ),
                    CustomButton(
                      minimumSize: const Size(0, 32),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      borderRadius: 16,
                      borderColor: AppColors.activeBorderColor,
                      borderWidth: 2,
                      backgroundColor: AppColors.secondaryColor,
                      boxShadow: const [
                        BoxShadow(
                          color: AppColors.activeBorderColor,
                          offset: Offset(2, 2),
                          blurRadius: 0,
                        ),
                      ],
                      vertical: 4,
                      horizontal: 14,
                      onPressButton: () => _showStartChatBottomSheet(context),
                      child: const Text(
                        '+ Yeni Mesaj',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white,
                          fontFamily: 'Sora',
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Arama Barı (CustomTextField)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: CustomTextField(
                  controller: _searchController,
                  hintText: 'Veli veya mesaj ara...',
                  activeBorderColor: AppColors.activeBorderColor,
                  borderColor: AppColors.borderColor,
                  prefixIcon: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: SvgPicture.asset(
                      AppAssets.searchIcon,
                      width: 20,
                      height: 20,
                      colorFilter: const ColorFilter.mode(
                        AppColors.borderColor,
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                  onChanged: (val) {
                    setState(() {
                      _searchQuery = val;
                    });
                  },
                ),
              ),
              const SizedBox(height: 14),

              // Neobrutalist Kategori Çipleri
              SizedBox(
                height: 46,
                child: ListView(
                  clipBehavior: Clip.none,
                  padding: const EdgeInsets.only(left: 16, right: 16, top: 2, bottom: 6),
                  scrollDirection: Axis.horizontal,
                  children: [
                    _buildCategoryChip('Tümü', ChatCategory.all),
                    _buildCategoryChip('Veliler', ChatCategory.teachers),
                    _buildCategoryChip('Sınıf Grupları', ChatCategory.groups),
                    _buildCategoryChip('Okul Duyuruları', ChatCategory.announcements),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Sohbet Listesi
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (filtered.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.borderColor, width: 2),
                        ),
                        child: const Center(
                          child: Text(
                            'Aramanız veya seçtiğiniz kategoriye ait mesaj bulunamadı.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              fontFamily: 'Sora',
                              color: Colors.grey,
                            ),
                          ),
                        ),
                      )
                    else
                      ...filtered.map((chat) => _buildChatItem(chat)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryChip(String label, ChatCategory category) {
    final isSelected = _selectedCategory == category;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedCategory = category;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        alignment: Alignment.center,
        margin: const EdgeInsets.only(right: 8, top: 2, bottom: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? AppColors.secondaryColor
                : AppColors.borderColor,
            width: isSelected ? 3 : 2,
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? AppColors.secondaryColor
                  : AppColors.borderColor,
              offset: const Offset(2, 2),
              blurRadius: 0,
            ),
          ],
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            fontFamily: 'Sora',
            color: isSelected
                ? AppColors.secondaryColor
                : Colors.black87,
            height: 1.0,
          ),
        ),
      ),
    );
  }

  Widget _buildChatItem(ChatItemModel chat) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ChatDetailView(chatItem: chat),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: chat.unreadCount > 0
                ? AppColors.activeBorderColor
                : AppColors.borderColor,
            width: chat.unreadCount > 0 ? 3 : 2,
          ),
          boxShadow: [
            BoxShadow(
              color: chat.unreadCount > 0
                  ? AppColors.activeBorderColor
                  : AppColors.borderColor,
              offset: const Offset(2, 2),
              blurRadius: 0,
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Avatar & Çevrim İçi İndikatör
            Stack(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: chat.category == ChatCategory.groups
                      ? AppColors.purpleColor
                      : AppColors.secondaryColor,
                  child: Text(
                    chat.title.split(' ').map((e) => e.isNotEmpty ? e[0] : '').take(2).join(),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      fontFamily: 'Sora',
                    ),
                  ),
                ),
                if (chat.isOnline)
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: AppColors.approveColor,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 12),

            // Sohbet Detayı
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          chat.title,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            fontFamily: 'Sora',
                            color: Colors.black87,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        chat.time,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Sora',
                          color: chat.unreadCount > 0
                              ? AppColors.secondaryColor
                              : Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                  Text(
                    chat.subtitle,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Sora',
                      color: Colors.grey[700],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          chat.lastMessage,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontFamily: 'Sora',
                            fontWeight: chat.unreadCount > 0
                                ? FontWeight.w700
                                : FontWeight.w400,
                            color: chat.unreadCount > 0
                                ? Colors.black87
                                : Colors.grey[700],
                          ),
                        ),
                      ),
                      if (chat.unreadCount > 0) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.secondaryColor,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${chat.unreadCount}',
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              fontFamily: 'Sora',
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
