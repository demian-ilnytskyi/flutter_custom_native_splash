import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class SendMessageSectionWidget extends SliverPersistentHeaderDelegate {
  const SendMessageSectionWidget({
    required this.bottomSafeAreaPadding,
    this.hasSelectedFiles = false,
  });

  final double bottomSafeAreaPadding;
  final bool hasSelectedFiles;

  @override
  double get minExtent =>
      54 + 6.h + bottomSafeAreaPadding + (hasSelectedFiles ? 80.h : 0);

  @override
  double get maxExtent =>
      54 + 6.h + bottomSafeAreaPadding + (hasSelectedFiles ? 80.h : 0);

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return _ChatField(
      bottomSafeAreaPadding: bottomSafeAreaPadding,
      hasSelectedFiles: hasSelectedFiles,
    );
  }

  @override
  bool shouldRebuild(covariant SendMessageSectionWidget oldDelegate) {
    return oldDelegate.bottomSafeAreaPadding != bottomSafeAreaPadding ||
        oldDelegate.hasSelectedFiles != hasSelectedFiles;
  }
}

class _ChatField extends StatelessWidget {
  const _ChatField({
    required this.bottomSafeAreaPadding,
    required this.hasSelectedFiles,
  });
  final double bottomSafeAreaPadding;
  final bool hasSelectedFiles;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<VoiceBloc, VoiceState, bool>(
      selector: (state) {
        return state.playerState != VoicePlayerState.initial &&
            state.playerState != VoicePlayerState.stopped;
      },
      builder: (context, isRecording) {
        return BlocSelector<
          ChatMessagesBloc,
          ChatMessagesState,
          ({bool showMic, bool cleanMessage})
        >(
          selector: (state) {
            return (
              showMic: state.messageText.isEmpty && state.selectedFiles.isEmpty,
              cleanMessage: state.messageText.isEmpty,
            );
          },
          builder: (context, state) {
            final showMic = state.showMic;
            final cleanMessage = state.cleanMessage;

            Widget content;

            content = Padding(
              padding: EdgeInsets.only(
                right: 8.w,
                left: 8.w,
                bottom: bottomSafeAreaPadding + 6,
              ),
              child: isRecording
                  ? const VoiceMessageRecords()
                  : StateFullTextFieldWidget(
                      hintText: context.l10n.sendAMessage,
                      value: cleanMessage ? '' : null,
                      readOnly: false,
                      onChanged: (value) {
                        context.read<ChatMessagesBloc>().add(
                          ChatMessagesEvent.messageEntered(value),
                        );
                      },
                      hideHint: true,
                      autocorrect: true,
                      textCapitalization: TextCapitalization.sentences,
                      suffixIcon: showMic
                          ? Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: SvgImageWidget(
                                    'assets/a2_chat_messages_screen_70.svg',
                                    size: 24.sp,
                                    color: appColorBlack,
                                    fit: BoxFit.none,
                                  ),
                                  style: ButtonStyle(
                                    padding: WidgetStatePropertyAll(
                                      EdgeInsets.all(10.r).copyWith(right: 5.w),
                                    ),
                                    shape: const WidgetStatePropertyAll(
                                      RoundedRectangleBorder(),
                                    ),
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  onPressed: () {
                                    context.read<VoiceBloc>().add(
                                      const VoiceEvent.startRecording(),
                                    );
                                  },
                                ),
                                IconButton(
                                  icon: SvgImageWidget(
                                    'assets/a2_chat_messages_screen_71.svg',
                                    size: 24.sp,
                                    color: appColorBlack,
                                    fit: BoxFit.none,
                                  ),
                                  // style: ButtonStyle(
                                  //   padding: WidgetStatePropertyAll(
                                  //     EdgeInsets.symmetric(vertical: 10.r),
                                  //   ),
                                  //   tapTargetSize:
                                  //       MaterialTapTargetSize.shrinkWrap,
                                  //   shape: const WidgetStatePropertyAll(
                                  //     RoundedRectangleBorder(),
                                  //   ),
                                  // ),
                                  style: ButtonStyle(
                                    padding: WidgetStatePropertyAll(
                                      EdgeInsets.all(
                                        10.r,
                                      ).copyWith(left: 5.w, right: 16.w),
                                    ),
                                    shape: WidgetStatePropertyAll(
                                      RoundedRectangleBorder(
                                        borderRadius: BorderRadius.horizontal(
                                          right: Radius.circular(24.r),
                                        ),
                                      ),
                                    ),
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  onPressed: () {
                                    context.read<ChatMessagesBloc>().add(
                                      const ChatMessagesEvent.attachImage(
                                        ImageSource.gallery,
                                      ),
                                    );
                                  },
                                ),
                                // IconButton(
                                //   icon: SvgImageWidget(
                                //     'assets/plus.svg',
                                //     size: 24.sp,
                                //     color: appColorBlack,
                                //     fit: BoxFit.none,
                                //   ),
                                //   style: ButtonStyle(
                                //     padding: WidgetStatePropertyAll(
                                //       EdgeInsets.all(
                                //         10.r,
                                //       ).copyWith(left: 5.w, right: 16.w),
                                //     ),
                                //     shape: WidgetStatePropertyAll(
                                //       RoundedRectangleBorder(
                                //         borderRadius: BorderRadius.
                                // horizontal(
                                //           right: Radius.circular(24.r),
                                //         ),
                                //       ),
                                //     ),
                                //     tapTargetSize:
                                //         MaterialTapTargetSize.shrinkWrap,
                                //   ),
                                //   onPressed: () {},
                                // ),
                              ],
                            )
                          : SendMessageButton(
                              onPressed: () {
                                context.read<ChatMessagesBloc>().add(
                                  const ChatMessagesEvent.sent(),
                                );
                              },
                            ),
                      prefixIcon: Padding(
                        padding: EdgeInsets.only(
                          top: 3.h,
                          bottom: 3.h,
                          left: 5.w,
                        ),
                        child: IconButton(
                          icon: SvgImageWidget(
                            'assets/a2_chat_messages_screen_72.svg',
                            color: appColorWhite,
                            size: 24.sp,
                            fit: BoxFit.none,
                          ),
                          style: ButtonStyle(
                            backgroundColor: const WidgetStatePropertyAll(
                              newbuton,
                            ),
                            padding: WidgetStatePropertyAll(
                              EdgeInsets.all(6.r),
                            ),
                          ),
                          onPressed: () => showMic
                              ? context.read<ChatMessagesBloc>().add(
                                  const ChatMessagesEvent.attachImage(
                                    ImageSource.camera,
                                  ),
                                )
                              : context.dialog.showSelectImageDialog(
                                  onImageSelected: (imageSource) =>
                                      context.read<ChatMessagesBloc>().add(
                                        ChatMessagesEvent.attachImage(
                                          imageSource,
                                        ),
                                      ),
                                ),
                        ),
                      ),
                      fillColor: chatFieldColor,
                      border: OutlineInputBorder(
                        borderSide: BorderSide(
                          color: chatFieldColor,
                          width: 1.w,
                        ),
                        borderRadius: BorderRadius.circular(32.r),
                      ),
                      focusBorder: OutlineInputBorder(
                        borderSide: BorderSide(
                          color: chatFieldColor,
                          width: 1.w,
                        ),
                        borderRadius: BorderRadius.circular(32.r),
                      ),
                      errorBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: red, width: 1.w),
                        borderRadius: BorderRadius.circular(32.r),
                      ),
                      focusErrorBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: red, width: 1.w),
                        borderRadius: BorderRadius.circular(32.r),
                      ),
                    ),
            );

            if (hasSelectedFiles && !isRecording) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [const _SelectedFilesList(), content],
              );
            } else {
              return content;
            }
          },
        );
      },
    );
  }
}

class _SelectedFilesList extends StatelessWidget {
  const _SelectedFilesList();

  @override
  Widget build(BuildContext context) {
    return BlocSelector<
      ChatMessagesBloc,
      ChatMessagesState,
      List<FilePickerItem>
    >(
      selector: (state) => state.selectedFiles,
      builder: (context, selectedFiles) {
        return SizedBox(
          height: 80.h,
          child: ListView.separated(
            padding: EdgeInsets.only(right: 8.w, left: 8.w, bottom: 8.h),
            scrollDirection: Axis.horizontal,
            itemCount: selectedFiles.length,
            separatorBuilder: (context, index) => SizedBox(width: 8.w),
            itemBuilder: (context, index) {
              final file = selectedFiles[index];
              return NetworkImageWidget(
                imageUrl: null,
                file: file,
                borderRadius: 12.r,
                size: 72.sp,
                imageBuilder:
                    ({
                      required context,
                      required imageProvider,
                      required isLoading,
                    }) => SizedBox(
                      width: 72.sp,
                      height: 72.sp,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12.r),
                          image: DecorationImage(
                            image: imageProvider,
                            fit: BoxFit.cover,
                          ),
                        ),
                        child: Align(
                          alignment: Alignment.topRight,
                          child: Padding(
                            padding: EdgeInsets.all(4.r),
                            child: IconButton(
                              icon: Icon(
                                Icons.close,
                                color: Colors.white,
                                size: 16.sp,
                              ),
                              onPressed: () {
                                context.read<ChatMessagesBloc>().add(
                                  ChatMessagesEvent.fileRemoved(index),
                                );
                              },
                              style: ButtonStyle(
                                padding: WidgetStatePropertyAll(
                                  EdgeInsets.all(4.r),
                                ),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                alignment: Alignment.center,
                                minimumSize: const WidgetStatePropertyAll(
                                  Size.zero,
                                ),
                                backgroundColor: const WidgetStatePropertyAll(
                                  Colors.black54,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
              );
            },
          ),
        );
      },
    );
  }
}
