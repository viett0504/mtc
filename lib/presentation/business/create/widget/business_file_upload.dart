import 'dart:math';

import 'package:base_getx/presentation/business/create/create_job_controller.dart';
import 'package:base_getx/presentation/payment_request/widgets/file_box.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class FileUploadField extends StatelessWidget {
  final CreateBusinessController controller;
  const FileUploadField({required this.controller, super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Obx(() {
          final file = controller.uploadedFiles.value;
          return GestureDetector(
            onTap: () async {
              final pickedFile = await controller.pickFile();
              controller.addUploadedFiles(pickedFile);
              // if (pickedFile != null) {
              //   controller.setUploadedFile(pickedFile);
              // }
            },
            child: DottedBorder(
              borderType: BorderType.RRect,
              radius: const Radius.circular(16),
              dashPattern: const [14, 14],
              color: Colors.grey,
              strokeWidth: 2,
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: file.isEmpty
                    ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(height: 8),

                      Icon(Icons.upload_file, color: Colors.red,size: 40,),
                      SizedBox(height: 25),
                      Text(
                        'JPEG/JPG, PNG, DOC/DOCX, PDF,... Tối đa 250MB',
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                          fontWeight: FontWeight.normal,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 8),

                    ],
                  ),
                )
                    : Stack(
                  children: [
                    Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.upload_file, color: Colors.red,size: 40,),
                          SizedBox(height: 10),
                        Text(
                          'JPEG/JPG, PNG, DOC/DOCX, PDF,... Tối đa 250MB',
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                            fontWeight: FontWeight.normal,
                          ),
                          textAlign: TextAlign.center,
                        ),
                          SizedBox(height: 8),
                          Text(
                            controller.totalFileSizeKB.toString(),
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                              fontWeight: FontWeight.normal,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: GestureDetector(
                        onTap: () {
                          controller.setUploadedFile(null);
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.7),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.close, color: Colors.white, size: 20),
                        ),
                      ),
                    )
                  ],
                ),
              ),
            ),
          );
        }),
        SizedBox(height: 16,),
        Obx(() => Column(
          children:
          (controller.uploadedFiles ?? [])
              .map((file) {
            return FileBox(
              fileName: file.name ?? 'Unknown File',
              fileSizeInBytes: file.size,
              iconData: Icons.close,
              onTap: () async {
                controller.uploadedFiles.remove(file);
              },
            );
          }).toList(),
        ))
      ],
    );
  }
}

