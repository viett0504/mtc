// import 'package:base_getx/config/router/app_router.dart';
// import 'package:base_getx/config/style/app_colors.dart';
// import 'package:base_getx/config/style/app_text.dart';
// import 'package:base_getx/config/style/text_styles.dart';
// import 'package:base_getx/presentation/payslip/controller.dart';
// import 'package:base_getx/utils/extensions/date_extentsion.dart';
// import 'package:base_getx/utils/extensions/string_extension.dart';
// import 'package:base_getx/utils/widgets/custom_snackbar.dart';
// import 'package:base_getx/utils/widgets/dialog.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:pull_to_refresh/pull_to_refresh.dart';

// class PaySlipListView extends StatefulWidget {
//   const PaySlipListView({super.key});

//   @override
//   State<PaySlipListView> createState() => _PaySlipListViewState();
// }

// class _PaySlipListViewState extends State<PaySlipListView>
//     with AutomaticKeepAliveClientMixin {
//   final _controller = PayslipController.call;
//   bool _isProcessingTap = false;

//   @override
//   void initState() {
//     _controller.getPaySlip();
//     super.initState();
//   }

//   Widget _buildDatePicker() => Row(
//         children: [
//           Expanded(
//             child: Padding(
//               padding: const EdgeInsets.all(8.0),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   const Text('Từ ngày', style: TextStyles.caption2),
//                   ElevatedButton(
//                     onPressed: () async {
//                       final date = await CustomDialog.showDatePickerDialog(
//                         context,
//                         title: 'Chọn ngày bắt đầu',
//                         initialDate: _controller.startDate,
//                         lastDate: DateTime.now(),
//                       );
//                       if (date != null) {
//                         _controller.setStartDate(date);
//                       }
//                     },
//                     style: ElevatedButton.styleFrom(
//                       shape: const RoundedRectangleBorder(
//                         borderRadius: BorderRadius.all(Radius.circular(12)),
//                       ),
//                     ),
//                     child: Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         Obx(
//                           () => Text(
//                             _controller.startDate.dayMonthYear(),
//                             style: TextStyles.bodyText
//                                 .copyWith(color: Colors.black),
//                           ),
//                         ),
//                         const Icon(Icons.calendar_month_outlined),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//           Expanded(
//             child: Padding(
//               padding: const EdgeInsets.all(8.0),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   const Text('Đến ngày', style: TextStyles.caption2),
//                   ElevatedButton(
//                     onPressed: () async {
//                       final date = await CustomDialog.showDatePickerDialog(
//                         context,
//                         title: 'Chọn ngày kết thúc',
//                         firstDate: _controller.startDate,
//                         initialDate: _controller.endDate,
//                       );
//                       if (date != null) {
//                         _controller.setEndDate(date);
//                       }
//                     },
//                     style: ElevatedButton.styleFrom(
//                       shape: const RoundedRectangleBorder(
//                           borderRadius: BorderRadius.all(Radius.circular(12))),
//                     ),
//                     child: Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         Obx(() => Text(_controller.endDate.dayMonthYear(),
//                             style: TextStyles.bodyText
//                                 .copyWith(color: Colors.black))),
//                         const Icon(Icons.calendar_month_outlined),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       );

//   @override
//   Widget build(BuildContext context) {
//     super.build(context);
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 8),
//       child: Column(
//         children: [
//           const SizedBox(height: 16),
//           // _buildDatePicker(),
//           Expanded(
//             child: Obx(
//               () => SmartRefresher(
//                 controller: _controller.listController,
//                 header: const WaterDropHeader(),
//                 onRefresh: () => _controller.getPaySlip(refresh: true),
//                 onLoading: _controller.getPaySlip,
//                 child: ListView.separated(
//                   itemCount: _controller.listPayslip.length,
//                   itemBuilder: (context, index) {
//                     final item = _controller.listPayslip[index];
//                     return Container(
//                       decoration: const BoxDecoration(
//                         color: Colors.white,
//                         borderRadius: BorderRadius.all(Radius.circular(16)),
//                       ),
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 16,
//                         vertical: 8,
//                       ),
//                       child: ListTile(
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(16),
//                         ),
//                         leading: Container(
//                             decoration: BoxDecoration(
//                                 color: const Color(0xFFFFECEC),
//                                 borderRadius: BorderRadius.circular(10)),
//                             padding: const EdgeInsets.all(4),
//                             child: const Icon(Icons.contact_mail_outlined,
//                                 color: AppColors.primary)),
//                         titleTextStyle:
//                             TextStyles.caption2.copyWith(color: Colors.black),
//                         subtitleTextStyle: TextStyles.caption2.copyWith(
//                             fontSize: 12, color: const Color(0xFF737373)),
//                         dense: true,
//                         title: Text(item.name),
//                         subtitle: Text(
//                             '${item.dateFrom.fromDateString()} - ${item.dateTo.fromDateString()}'),
//                         onTap: () async {
//                           if (_isProcessingTap) return;
//                           setState(() => _isProcessingTap = true);
//                           print('Opening password dialog for item: ${item.id}');
//                           final password = await CustomDialog.showInputDialog(
//                             context,
//                             title: 'Nhập mật khẩu',
//                             hint: 'Nhập mật khẩu của bạn',
//                             maxLine: 1,
//                             obscureText: true,
//                           );
//                           if (password != null && password.isNotEmpty) {
//                             if (_controller.isPasswordValid(password)) {
//                               await Get.toNamed(
//                                 Routes.payslipDetail,
//                                 arguments: item.id,
//                               );
//                             } else {
//                               CustomSnackbar.showCustomSnackBar(
//                                 context,
//                                 AppStrings.wrongPassword,
//                                 SnackbarType.error,
//                               );
//                             }
//                           }
//                           else if( password!.isEmpty ){
//                             CustomSnackbar.showCustomSnackBar(
//                               context,
//                               AppStrings.passwordRequired,
//                               SnackbarType.error,
//                             );
//                           }
//                           setState(() => _isProcessingTap = false);
//                         },
//                       ),
//                     );
//                   },
//                   separatorBuilder: (context, index) =>
//                       const SizedBox(height: 8),
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   @override
//   bool get wantKeepAlive => true;
// }
