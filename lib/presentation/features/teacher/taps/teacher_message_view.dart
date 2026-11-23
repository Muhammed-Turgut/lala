import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lala/core/constants/app_assets.dart';
import 'package:lala/core/constants/app_colors.dart';
import 'package:lala/core/models/chat_item_model.dart';
import 'package:lala/presentation/features/parent/taps/chat_detail_view.dart';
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
      subtitle: 'Ayşe Yılmaz',
      lastMessage: 'Hocam, ödev konusunu anlayamadık tekrar eder misiniz?',
      time: '14:32',
      category: ChatCategory.teachers,
      unreadCount: 1,
    ),
    ChatItemModel(
      id: 'tc2',
      studentIndex: 0,
      title: '4-A Sınıfı Veli Grubu',
      subtitle: '24 Üye · Resmi Duyuru Kanalı',
      lastMessage: 'Canan Arslan: Cuma günü müze gezimiz olacaktır.',
      time: '11:15',
      category: ChatCategory.groups,
      unreadCount: 0,
    ),
    ChatItemModel(
      id: 'tc3',
      studentIndex: 1,
      title: 'Mehmet Demir (Ahmet Velisi)',
      subtitle: 'Mehmet Demir',
      lastMessage: 'Görüşme saatiniz ne zamandı hocam?',
      time: 'Dün',
      category: ChatCategory.teachers,
      unreadCount: 0,
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filteredChats = _chats.where((chat) {
      if (_selectedCategory == ChatCategory.teachers &&
          chat.category != ChatCategory.teachers) {
        return false;
      }
      if (_selectedCategory == ChatCategory.groups &&
          chat.category != ChatCategory.groups) {
        return false;
      }
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        final matchesTitle = chat.title.toLowerCase().contains(q);
        final matchesSubtitle = chat.subtitle.toLowerCase().contains(q);
        final matchesMsg = chat.lastMessage.toLowerCase().contains(q);
        if (!matchesTitle && !matchesSubtitle && !matchesMsg) return false;
      }
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.scaffoldColor,
      appBar: AppBar(
        backgroundColor: AppColors.secondaryColor,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'İletişim & Mesajlar',
          style: TextStyle(
            color: Colors.white,
            fontFamily: 'Sora',
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Column(
        children: [
          _buildSearchAndFilters(),
          Expanded(
            child: filteredChats.isEmpty
                ? _buildEmptyState()
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: filteredChats.length,
                    separatorBuilder: (_, _) => const Divider(
                      height: 1,
                      indent: 72,
                      endIndent: 16,
                      color: AppColors.inactiveBorder,
                    ),
                    itemBuilder: (context, index) {
                      return _buildChatItem(filteredChats[index]);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilters() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Column(
        children: [
          CustomTextField(
            controller: _searchController,
            hintText: 'Veli adı veya mesaj ara...',
            prefixIcon: Padding(
              padding: const EdgeInsets.all(12.0),
              child: SvgPicture.asset(
                AppAssets.searchIcon,
                colorFilter: const ColorFilter.mode(
                  Colors.grey,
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
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFilterChip('Tümü', ChatCategory.all),
                const SizedBox(width: 8),
                _buildFilterChip('Veliler', ChatCategory.teachers),
                const SizedBox(width: 8),
                _buildFilterChip('Sınıf Grupları', ChatCategory.groups),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, ChatCategory category) {
    final isSelected = _selectedCategory == category;
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          fontFamily: 'Sora',
          fontSize: 12,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          color: isSelected ? Colors.white : Colors.black87,
        ),
      ),
      selected: isSelected,
      selectedColor: AppColors.secondaryColor,
      backgroundColor: Colors.grey.shade100,
      side: BorderSide(
        color:
            isSelected ? AppColors.activeBorderColor : AppColors.borderColor,
      ),
      onSelected: (_) {
        setState(() {
          _selectedCategory = category;
        });
      },
    );
  }

  Widget _buildChatItem(ChatItemModel chat) {
    return ListTile(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ChatDetailView(chatItem: chat),
          ),
        );
      },
      leading: CircleAvatar(
        radius: 24,
        backgroundColor: AppColors.secondaryColor,
        child: Text(
          chat.title.isNotEmpty ? chat.title[0] : 'V',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
            fontFamily: 'Sora',
          ),
        ),
      ),
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              chat.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                fontFamily: 'Sora',
              ),
            ),
          ),
          Text(
            chat.time,
            style: const TextStyle(
              fontSize: 11,
              color: Colors.grey,
              fontFamily: 'Sora',
            ),
          ),
        ],
      ),
      subtitle: Text(
        chat.lastMessage,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 12,
          color: Colors.grey.shade700,
          fontFamily: 'Sora',
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Text(
        'Aramanızla eşleşen mesaj bulunamadı.',
        style: TextStyle(
          color: Colors.grey,
          fontFamily: 'Sora',
        ),
      ),
    );
  }
}
