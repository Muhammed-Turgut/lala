import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lala/core/constants/app_assets.dart';
import 'package:lala/core/constants/app_colors.dart';
import 'package:lala/core/models/class_gallery_item_model.dart';
import 'package:lala/presentation/view_models/class_view_model.dart';
import 'package:lala/presentation/view_models/parent_profile_view_model.dart';
import 'package:lala/presentation/view_models/teacher_profile_view_model.dart';
import 'package:lala/presentation/widgets/common/common_message_bar.dart';
import 'package:lala/presentation/widgets/common/custom_button.dart';
import 'package:lala/presentation/widgets/common/custom_text_filed.dart';
import 'package:provider/provider.dart';

class InstagramGalleryPostCard extends StatefulWidget {
  const InstagramGalleryPostCard({
    required this.item,
    this.onDelete,
    super.key,
  });

  final ClassGalleryItemModel item;
  final VoidCallback? onDelete;

  @override
  State<InstagramGalleryPostCard> createState() =>
      _InstagramGalleryPostCardState();
}

class _InstagramGalleryPostCardState extends State<InstagramGalleryPostCard> {
  void _toggleLike() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final isCurrentlyLiked = widget.item.isLikedBy(user.uid);
    context.read<ClassViewModel>().toggleGalleryItemLike(
          classId: widget.item.classId,
          itemId: widget.item.id,
          userUid: user.uid,
          isLiked: !isCurrentlyLiked,
        );
  }

  void _showCommentsBottomSheet() {
    final commentController = TextEditingController();
    bool isPosting = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (bottomSheetContext) {
        return StatefulBuilder(
          builder: (modalContext, setModalState) {
            final viewInsetsBottom =
                MediaQuery.of(bottomSheetContext).viewInsets.bottom;
            final viewPaddingBottom =
                MediaQuery.of(bottomSheetContext).padding.bottom;
            final extraBottomPadding =
                viewInsetsBottom > 0 ? (viewInsetsBottom + 16) : (viewPaddingBottom + 16);

            return Container(
              height: MediaQuery.of(bottomSheetContext).size.height * 0.65,
              padding: EdgeInsets.fromLTRB(20, 20, 20, extraBottomPadding),
              decoration: const BoxDecoration(
                color: AppColors.scaffoldColor,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Veli ve Öğretmen Yorumları',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          fontFamily: 'Sora',
                          color: Colors.black87,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.pop(bottomSheetContext),
                        child: SvgPicture.asset(
                          AppAssets.cancelIcon,
                          width: 26,
                          height: 26,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Real-time Comments Stream List
                  Expanded(
                    child: StreamBuilder<List<GalleryCommentModel>>(
                      stream: context
                          .read<ClassViewModel>()
                          .streamGalleryComments(
                            classId: widget.item.classId,
                            itemId: widget.item.id,
                          ),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const Center(
                            child: CircularProgressIndicator(
                              color: AppColors.purpleColor,
                            ),
                          );
                        }

                        final comments = snapshot.data ?? const [];

                        if (comments.isEmpty) {
                          return const Center(
                            child: Text(
                              'Henüz yorum yapılmadı. İlk yorumu siz yazın!',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey,
                                fontFamily: 'Sora',
                              ),
                            ),
                          );
                        }

                        return ListView.separated(
                          itemCount: comments.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final comment = comments[index];
                            return Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      color: AppColors.purpleColor.withAlpha(25),
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: AppColors.purpleBorderColor.withAlpha(60),
                                        width: 1.5,
                                      ),
                                    ),
                                    child: Center(
                                      child: SvgPicture.asset(
                                        AppAssets.defaultUserIcon,
                                        width: 20,
                                        height: 20,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          comment.authorName,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w800,
                                            fontFamily: 'Sora',
                                            color: Colors.black87,
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          comment.content,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontFamily: 'Sora',
                                            color: Colors.black87,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 12),
                  CustomTextField(
                    controller: commentController,
                    labelText: 'Yorumunuzu Yazın',
                    hintText: 'Harika bir fotoğraf! 👏',
                  ),
                  const SizedBox(height: 12),
                  CustomButton(
                    borderRadius: 16,
                    borderColor: AppColors.purpleBorderColor,
                    borderWidth: 2,
                    backgroundColor: AppColors.purpleColor,
                    boxShadow: const [
                      BoxShadow(
                        color: AppColors.purpleBorderColor,
                        offset: Offset(2, 2),
                        blurRadius: 0,
                      ),
                    ],
                    isLoading: isPosting,
                    onPressButton: isPosting
                        ? null
                        : () async {
                            final text = commentController.text.trim();
                            if (text.isEmpty) return;

                            final user = FirebaseAuth.instance.currentUser;
                            final parentModel = context
                                .read<ParentProfileViewModel>()
                                .state
                                .parent;
                            final teacherModel = context
                                .read<TeacherProfileViewModel>()
                                .state
                                .teacher;
                            final String authorName;
                            if (parentModel != null &&
                                parentModel.uid == user?.uid &&
                                parentModel.fullName.isNotEmpty) {
                              authorName = '${parentModel.fullName} (Veli)';
                            } else if (teacherModel != null &&
                                teacherModel.uid == user?.uid &&
                                teacherModel.fullName.isNotEmpty) {
                              authorName =
                                  '${teacherModel.fullName} (Öğretmen)';
                            } else {
                              authorName =
                                  user?.displayName ?? 'Veli / Öğretmen';
                            }

                            setModalState(() => isPosting = true);

                            final success = await context
                                .read<ClassViewModel>()
                                .addGalleryComment(
                                  classId: widget.item.classId,
                                  itemId: widget.item.id,
                                  authorName: authorName,
                                  content: text,
                                );

                            setModalState(() => isPosting = false);

                            if (success) {
                              commentController.clear();
                              if (bottomSheetContext.mounted) {
                                CommonMessageBar.showError(
                                  bottomSheetContext,
                                  'Yorumunuz paylaşıldı.',
                                );
                              }
                            }
                          },
                    child: const Text(
                      'Yorum Yap',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'Sora',
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final isLiked = user != null && widget.item.isLikedBy(user.uid);
    final avatarLetter = widget.item.teacherName.isNotEmpty
        ? widget.item.teacherName[0].toUpperCase()
        : 'Ö';

    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.borderColor,
          width: 1.5,
        ),
        boxShadow: const [
          BoxShadow(
            color: AppColors.borderColor,
            offset: Offset(2, 2),
            blurRadius: 0,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Post Header (Öğretmen Bilgisi)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: AppColors.secondaryColor.withAlpha(30),
                  child: Text(
                    avatarLetter,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Sora',
                      color: AppColors.secondaryColor,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.item.teacherName,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          fontFamily: 'Sora',
                          color: Colors.black87,
                        ),
                      ),
                      Text(
                        widget.item.teacherBranch ?? 'Sınıf Fotoğrafı',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Sora',
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                if (widget.onDelete != null)
                  IconButton(
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      color: AppColors.turkishColor,
                      size: 20,
                    ),
                    onPressed: widget.onDelete,
                  ),
              ],
            ),
          ),

          // Post Body (Fotoğraf Görseli)
          Container(
            height: 200,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.grey[100],
            ),
            child: Image.network(
              widget.item.imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: Colors.grey[200],
                  child: const Center(
                    child: Icon(
                      Icons.broken_image_rounded,
                      color: Colors.grey,
                      size: 40,
                    ),
                  ),
                );
              },
            ),
          ),

          // Post Action Bar (SVG İkonlu Beğen & Yorum Butonları)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    // Beğeni Butonu (SVG)
                    GestureDetector(
                      onTap: _toggleLike,
                      child: SvgPicture.asset(
                        isLiked
                            ? AppAssets.likeSelectedIcon
                            : AppAssets.likeDefaultIcon,
                        width: 24,
                        height: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Yorum Butonu (SVG)
                    GestureDetector(
                      onTap: _showCommentsBottomSheet,
                      child: SvgPicture.asset(
                        AppAssets.commentIcon,
                        width: 24,
                        height: 24,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Beğeni & Yorum Sayısı
                Text(
                  '${widget.item.likeCount} Beğeni · ${widget.item.commentCount} Veli Yorumu',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'Sora',
                    color: Colors.black87,
                  ),
                ),

                // Açıklama / Caption Metni
                if (widget.item.caption != null &&
                    widget.item.caption!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  RichText(
                    text: TextSpan(
                      style: const TextStyle(
                        fontSize: 12,
                        fontFamily: 'Sora',
                        color: Colors.black87,
                      ),
                      children: [
                        TextSpan(
                          text: '${widget.item.teacherName} ',
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        TextSpan(text: widget.item.caption!),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
