import 'package:base_getx/common/generated/assets.gen.dart';
import 'package:base_getx/config/style/app_colors.dart';
import 'package:base_getx/config/style/text_styles.dart';
import 'package:base_getx/core/repository/repository.dart';
import 'package:base_getx/presentation/ai_chat/controller.dart';
import 'package:base_getx/presentation/ai_chat/widgets/voice_recorder.dart';
import 'package:base_getx/utils/extensions/string_extension.dart';
import 'package:base_getx/utils/widgets/text_field.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:get/get.dart';
import 'package:get/get_rx/src/rx_workers/utils/debouncer.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class AIChatPage extends StatefulWidget {
  const AIChatPage({super.key});

  @override
  State<AIChatPage> createState() => _AIChatPageState();
}

class _AIChatPageState extends State<AIChatPage> {
  late final AIChatController _controller;
  bool _enableSend = false;
  bool _isRecording = false;

  @override
  void initState() {
    super.initState();
    _controller = AIChatController();
    if (Get.isRegistered<AIChatController>()) {
      Get.replace(_controller);
    } else {
      Get.put(_controller);
    }
    _controller.getConversation();
  }

  void _onFilePicker() async {
    final result = await FilePicker.platform.pickFiles();
    if (result != null) {
      //File file = File(result.files.single.path!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: IconButton(
          style: IconButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            backgroundColor: Colors.white,
            elevation: 1, // Nổi lên
            shadowColor: Colors.black54,
          ),
          onPressed: () => Get.back(),
          icon: const Icon(
            Icons.arrow_back_ios_new,
            size: 16,
            color: Colors.black,
          ),
        ),
      ),
      body: Column(
        children: [
          const SizedBox(height: 32),
          Expanded(
            child: Obx(
              () => SmartRefresher(
                controller: _controller.listController,
                header: const WaterDropHeader(),
                reverse: true,
                onRefresh: () async {
                  _controller.getConversation();
                },
                child: ListView.builder(
                  itemCount: _controller.conversation.length,
                  reverse: true,
                  padding: const EdgeInsets.only(top: 100),
                  itemBuilder: (_, index) {
                    final item = _controller.conversation[index];
                    if (item.authorId != UserRepository.call.partnerId) {
                      return Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(color: AppColors.border),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          margin: const EdgeInsets.only(
                            top: 8,
                            bottom: 8,
                            left: 8,
                            right: 50,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          child: _controller.loading.value && index == 0
                              ? Lottie.asset(
                                  Assets.images.loading.path,
                                  width: 36,
                                  height: 36,
                                  fit: BoxFit.fill,
                                )
                              : Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.authorName,
                                      style: TextStyles.bodyText.copyWith(
                                        fontSize: 12,
                                        color: const Color(0xFF4A4A4A),
                                      ),
                                    ),
                                    HtmlWidget(item.body),
                                    Text(
                                      item.date.fullDateTimeString(),
                                      style: TextStyles.bodyText.copyWith(
                                        fontSize: 12,
                                        color: const Color(0xFF9F9F9F),
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      );
                    } else {
                      return Align(
                        alignment: Alignment.centerRight,
                        child: Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFFC6ECFF),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          margin: const EdgeInsets.only(
                            top: 8,
                            bottom: 8,
                            left: 50,
                            right: 8,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              HtmlWidget(item.body),
                              Text(
                                item.date.fullDateTimeString(),
                                style: TextStyles.bodyText.copyWith(
                                  fontSize: 12,
                                  color: const Color(0xFF9F9F9F),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }
                  },
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
            child: _isRecording
                ? VoiceRecorderWidget(
                    onRecordComplete: (path) {
                      setState(() {
                        _isRecording = false;
                      });
                    },
                  )
                : InputTextField(
                    borderRadius: BorderRadius.circular(16),
                    hintText: 'Nhập tin nhắn...',
                    isDense: false,
                    controller: _controller.inputController,
                    onChange: (value) {
                      Debouncer(delay: const Duration(milliseconds: 500))
                          .call(() {
                        setState(() {
                          _enableSend = value.isNotEmpty;
                        });
                      });
                    },
                    onFieldSubmitted: (value) {
                      if (value.isEmpty || value.isBlank == true) return;
                      _controller.sendMessage(value);
                      _controller.inputController.clear();
                    },
                    suffixIcon: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        // IconButton(
                        //   onPressed: () async {
                        //     final record = AudioRecorder();
                        //     if (await record.hasPermission()) {
                        //       setState(() {
                        //         _isRecording = true;
                        //       });
                        //     } else {
                        //       if (context.mounted) {
                        //         CustomSnackbar.showCustomSnackBar(
                        //           context,
                        //           'Vui lòng cấp quyền trong cài đặt',
                        //           SnackbarType.warning,
                        //         );
                        //       }
                        //     }
                        //   },
                        //   icon: const Icon(
                        //     Icons.mic_none_outlined,
                        //     color: Colors.black,
                        //   ),
                        // ),
                        // Visibility(
                        //   visible: !_enableSend,
                        //   child: IconButton(
                        //       onPressed: () => _onFilePicker(),
                        //       icon: const Icon(
                        //         Icons.attach_file_rounded,
                        //         color: Colors.black,
                        //       )),
                        // ),
                        Visibility(
                          visible: _enableSend,
                          child: IconButton(
                            onPressed: () {
                              if (_controller.loading.value) return;
                              if (_controller.inputController.text.isEmpty ||
                                  _controller.inputController.text.isBlank ==
                                      true) {
                                return;
                              }
                              _controller.sendMessage(
                                _controller.inputController.text,
                              );
                              _controller.inputController.clear();
                            },
                            icon: Icon(
                              Icons.send_rounded,
                              color: _controller.loading.value
                                  ? Colors.grey
                                  : Colors.black,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
