import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:lala/core/constants/app_assets.dart';
import 'package:lala/core/constants/app_colors.dart';
import 'package:lala/presentation/widgets/common/custom_back_button.dart';
import 'package:lala/presentation/widgets/common/custom_button.dart';
import 'package:lala/presentation/widgets/common/custom_text_filed.dart';

class AiChatMessage {
  AiChatMessage({
    required this.id,
    required this.text,
    required this.isUser,
    required this.timestamp,
  });

  final String id;
  final String text;
  final bool isUser;
  final DateTime timestamp;
}

class TeacherAiChatView extends StatefulWidget {
  const TeacherAiChatView({super.key});

  @override
  State<TeacherAiChatView> createState() => _TeacherAiChatViewState();
}

class _TeacherAiChatViewState extends State<TeacherAiChatView> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isTyping = false;

  final List<AiChatMessage> _messages = [
    AiChatMessage(
      id: '1',
      text:
          'Merhaba Canan Öğretmenim! 🤖\n\nBen Lala Yapay Zekâ Asistanınız. Sınıf ödevlerinin otomatik değerlendirmeleri, öğrencilerin kazanım eksikleri veya sonraki ders için soru tavsiyeleri hakkında sorularınızı yanıtlamaya hazırım.',
      isUser: false,
      timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
    ),
  ];

  final List<String> _suggestedPrompts = [
    '📊 4-A ödev teslim analizi',
    '🎯 Zeynep Yılmaz eksik kazanımları',
    '📝 Matematik ödev soru önerisi üret',
    '📸 Fotoğraflı ödev değerlendirmeleri',
  ];

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _sendMessage([String? customText]) {
    final text = (customText ?? _messageController.text).trim();
    if (text.isEmpty) return;

    final userMsg = AiChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: text,
      isUser: true,
      timestamp: DateTime.now(),
    );

    setState(() {
      _messages.add(userMsg);
      if (customText == null) {
        _messageController.clear();
      }
      _isTyping = true;
    });

    _scrollToBottom();

    // Mock AI Response simulation
    Future.delayed(const Duration(milliseconds: 800), () {
      if (!mounted) return;
      final aiResponse = _generateMockAiResponse(text);
      setState(() {
        _isTyping = false;
        _messages.add(
          AiChatMessage(
            id: (DateTime.now().millisecondsSinceEpoch + 1).toString(),
            text: aiResponse,
            isUser: false,
            timestamp: DateTime.now(),
          ),
        );
      });
      _scrollToBottom();
    });
  }

  String _generateMockAiResponse(String query) {
    final q = query.toLowerCase();
    if (q.contains('analiz') || q.contains('ödev') || q.contains('teslim')) {
      return '📊 **4-A Sınıfı Ödev Analizi Özeti:**\n\n- Toplam 24 öğrenciden 21\'i ödevi başarıyla tamamladı.\n- 3 öğrenci teslim etmedi.\n- Yapay zekâ taramasına göre 4. soru (Kesirlerde Payda Eşitleme) sınıf genelinde en çok hata yapılan soru oldu.\n\nBir sonraki derste bu konuyu kısa bir pekiştirme etkinliğiyle tekrar etmenizi öneririm!';
    }
    if (q.contains('zeynep') || q.contains('kazanım')) {
      return '🎯 **Zeynep Yılmaz - Kazanım Durumu:**\n\n- Kesirlerle İşlemler: %65 (Destek Gerekiyor)\n- Doğal Sayılarda Çarpma: %90 (Çok İyi)\n\nZeynep için evde yapabileceği 3 farklı pratik soru varyasyonu hazırlamamı ister misiniz?';
    }
    if (q.contains('fotoğraf') || q.contains('değerlendirme')) {
      return '📸 **Yapay Zekâ Fotoğraf Taraması:**\n\nÖğrenciler ödev fotoğraflarını yüklediğinde sistem optik & el yazısı karakter tanıma (OCR) ile çözümleri inceler, doğruluğu puanlar ve hatalı adımları karatahta panonuzda özetler.';
    }
    return 'Öğretmenim, sorunuz not alındı! Yapay zekâ model entegrasyonu tamamlandığında sınıflarınıza ait canlı veri ambarı ile bu sorunuza anlık derin analiz yanıtı sunulacaktır. 🚀';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldColor,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(64),
        child: Container(
          decoration: const BoxDecoration(
            color: AppColors.secondaryColor,
            border: Border(
              bottom: BorderSide(color: AppColors.activeBorderColor, width: 3),
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12.0),
              child: Row(
                children: [
                  CustomBackButton(
                    onTap: () {
                      if (context.canPop()) {
                        context.pop();
                      } else {
                        context.go('/teacher_home');
                      }
                    },
                  ),
                  const SizedBox(width: 12),
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.activeBorderColor,
                        width: 2,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(6.0),
                      child: Image.asset(
                        AppAssets.floatActionButton,
                        fit: BoxFit.contain,
                        errorBuilder: (_, _, _) => const Icon(
                          Icons.smart_toy_rounded,
                          color: AppColors.secondaryColor,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Lala AI Asistanı',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            fontFamily: 'Sora',
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'Ödev & Müfredat Danışmanı',
                          style: TextStyle(
                            fontSize: 11,
                            fontFamily: 'Sora',
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 115),
              itemCount: _messages.length + (_isTyping ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == _messages.length) {
                  return _buildTypingIndicator();
                }
                final message = _messages[index];
                return _buildMessageBubble(message);
              },
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_messages.length <= 2) _buildSuggestedPrompts(),
                _buildInputArea(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(AiChatMessage message) {
    final isUser = message.isUser;
    final timeStr =
        '${message.timestamp.hour.toString().padLeft(2, '0')}:${message.timestamp.minute.toString().padLeft(2, '0')}';

    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        mainAxisAlignment:
            isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isUser) ...[
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppColors.secondaryColor.withAlpha(30),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.activeBorderColor,
                  width: 1.5,
                ),
              ),
              child: const Center(
                child: Icon(
                  Icons.smart_toy_rounded,
                  size: 18,
                  color: AppColors.secondaryColor,
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isUser ? AppColors.secondaryColor : Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(18),
                  topRight: const Radius.circular(18),
                  bottomLeft: Radius.circular(isUser ? 18 : 4),
                  bottomRight: Radius.circular(isUser ? 4 : 18),
                ),
                border: Border.all(
                  color: isUser
                      ? AppColors.activeBorderColor
                      : AppColors.borderColor,
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: isUser
                        ? AppColors.activeBorderColor.withAlpha(50)
                        : Colors.black.withAlpha(15),
                    offset: const Offset(2, 2),
                    blurRadius: 0,
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    message.text,
                    style: TextStyle(
                      fontSize: 14,
                      fontFamily: 'Sora',
                      height: 1.35,
                      color: isUser ? Colors.white : Colors.black87,
                      fontWeight:
                          isUser ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Align(
                    alignment: Alignment.bottomRight,
                    child: Text(
                      timeStr,
                      style: TextStyle(
                        fontSize: 10,
                        fontFamily: 'Sora',
                        color: isUser ? Colors.white70 : Colors.grey[600],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (isUser) ...[
            const SizedBox(width: 8),
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppColors.inactiveBorder,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.all(4.0),
                  child: SvgPicture.asset(AppAssets.defaultUserIcon),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.borderColor, width: 2),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.secondaryColor,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Yapay zekâ yanıt yazıyor...',
                  style: TextStyle(
                    fontSize: 12,
                    fontFamily: 'Sora',
                    color: Colors.grey[700],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestedPrompts() {
    return Container(
      height: 44,
      margin: const EdgeInsets.only(bottom: 8),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _suggestedPrompts.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final prompt = _suggestedPrompts[index];
          return ActionChip(
            backgroundColor: Colors.white,
            side: const BorderSide(color: AppColors.secondaryColor, width: 1.5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            label: Text(
              prompt,
              style: const TextStyle(
                fontSize: 12,
                fontFamily: 'Sora',
                fontWeight: FontWeight.w700,
                color: AppColors.secondaryColor,
              ),
            ),
            onPressed: () => _sendMessage(prompt),
          );
        },
      ),
    );
  }

  Widget _buildInputArea() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: CustomTextField(
                controller: _messageController,
                hintText: 'Yapay zekaya ödev / ders hakkında sorun...',
                onSubmitted: (_) => _sendMessage(),
              ),
            ),
            const SizedBox(width: 8),
            CustomButton(
              width: 48,
              height: 48,
              borderRadius: 14,
              backgroundColor: AppColors.secondaryColor,
              borderColor: AppColors.activeBorderColor,
              borderWidth: 2,
              padding: EdgeInsets.zero,
              onPressButton: () => _sendMessage(),
              child: const Icon(
                Icons.send_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
