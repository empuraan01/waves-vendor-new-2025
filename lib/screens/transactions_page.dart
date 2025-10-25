// import 'dart:async';
// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import 'package:waves_vendor/models/transaction.dart';
// import 'package:waves_vendor/services/services.dart';

// class TransactionsScreen extends StatefulWidget {
//   const TransactionsScreen({Key? key}) : super(key: key);

//   @override
//   _TransactionsScreenState createState() => _TransactionsScreenState();
// }

// class _TransactionsScreenState extends State<TransactionsScreen> {
//   late Future<List<Transaction>> _transactionsFuture;
//   Timer? _timer; 
//   final Duration pollingInterval = const Duration(seconds: 30); 

//   @override
//   void initState() {
//     super.initState();
//     _fetchTransactions(); 
//     _startPolling(); 
//   }

//   @override
//   void dispose() {
//     _timer?.cancel(); 
//     super.dispose();
//   }

//   void _startPolling() {
//     _timer = Timer.periodic(pollingInterval, (Timer timer) {
//       _fetchTransactions(); 
//     });
//   }

//   void _fetchTransactions() {
//     setState(() {
//       _transactionsFuture = Services().transactions();
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return SafeArea(
//       child: Scaffold(
//         appBar: AppBar(
//           centerTitle: true,
//           title: const Text(
//             "Transactions",
//             style: TextStyle(
//               fontFamily: 'VinaSans',
//               fontSize: 40.0,
//               fontWeight: FontWeight.bold,
//               color: Colors.black,
//             ),
//           ),
//         ),
//         body: FutureBuilder<List<Transaction>>(
//           future: _transactionsFuture,
//           builder: (context, snapshot) {
//             if (snapshot.connectionState == ConnectionState.waiting) {
//               return const Center(child: CircularProgressIndicator());
//             } else if (snapshot.hasError) {
//               return Center(
//                 child: Text('Error: ${snapshot.error}', style: const TextStyle(color: Colors.red)),
//               );
//             } else if (snapshot.hasData && snapshot.data!.isNotEmpty) {
//               final transactions = snapshot.data!;
//               return ListView.builder(
//                 padding: const EdgeInsets.all(8),
//                 itemCount: transactions.length,
//                 itemBuilder: (context, index) {
//                   final transaction = transactions[index];
//                   return Card(
//                     margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
//                     elevation: 6,
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                     child: Padding(
//                       padding: const EdgeInsets.all(16.0),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           // Text(
//                           //   'Transaction ID: ${transaction.id}',
//                           //   style: const TextStyle(
//                           //     fontSize: 16,
//                           //     fontWeight: FontWeight.bold,
//                           //     color: Colors.black87,
//                           //   ),
//                           // ),
//                           const SizedBox(height: 8),
//                           Text(
//                             'Customer ID: ${transaction.studentId}',
//                             style: TextStyle(
//                               fontSize: 14,
//                               fontWeight: FontWeight.w600,
//                               color: Colors.blueGrey[700],
//                             ),
//                           ),
//                           const SizedBox(height: 4),
//                           // Text(
//                           //   'Vendor: ${transaction.vendorId}',
//                           //   style: TextStyle(
//                           //     fontSize: 14,
//                           //     color: Colors.grey[600],
//                           //   ),
//                           // ),
//                           // const SizedBox(height: 8),
//                           Text(
//                             'Amount: ₹${transaction.amount}',
//                             style: const TextStyle(
//                               fontSize: 20,
//                               fontWeight: FontWeight.bold,
//                               color: Colors.green,
//                             ),
//                           ),
//                           const SizedBox(height: 8),
//                           Text(
//                             'Date: ${DateFormat.yMMMd().add_jm().format(transaction.timestamp.toLocal())}',
//                             style: TextStyle(
//                               fontSize: 14,
//                               color: Colors.grey[600],
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   );
//                 },
//               );
//             }
//             return const Center(
//               child: Text(
//                 'No transactions available.',
//                 style: TextStyle(
//                   fontSize: 18,
//                   color: Colors.grey,
//                 ),
//               ),
//             );
//           },
//         ),
//       ),
//     );
//   }
// }
