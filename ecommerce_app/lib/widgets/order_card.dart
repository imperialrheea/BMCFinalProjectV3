import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class ManageOrdersScreen extends StatefulWidget {
  const ManageOrdersScreen({Key? key}) : super(key: key);

  @override
  State<ManageOrdersScreen> createState() => _ManageOrdersScreenState();
}

class _ManageOrdersScreenState extends State<ManageOrdersScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Orders'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore.collection('orders').orderBy('createdAt', descending: true).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('No orders found.'));
          }

          return ListView.builder(
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              final order = snapshot.data!.docs[index];
              final orderData = order.data() as Map<String, dynamic>;
              final totalPrice = orderData['totalPrice'] as num;
              final items = orderData['items'] as List<dynamic>;
              final status = orderData['status'] as String;
              final timestamp = orderData['createdAt'] as Timestamp?;

              String formattedDate = 'N/A';
              if (timestamp != null) {
                DateTime dateTime = timestamp.toDate();
                formattedDate = DateFormat('MMMM d, yyyy - h:mm a').format(dateTime);
              }

              return ListTile(
                title: Text('Order Date: $formattedDate'),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Total Price: \$${totalPrice.toStringAsFixed(2)}'),
                    Text('Item Count: ${items.length}'),
                  ],
                ),
                trailing: _buildStatusChip(status),
                onTap: () => _showUpdateStatusDialog(context, order.id, status),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    Color chipColor;
    switch (status) {
      case 'Pending':
        chipColor = Colors.orange;
        break;
      case 'Processing':
        chipColor = Colors.blue;
        break;
      case 'Shipped':
        chipColor = Colors.deepPurple;
        break;
      case 'Delivered':
        chipColor = Colors.green;
        break;
      case 'Cancelled':
        chipColor = Colors.red;
        break;
      default:
        chipColor = Colors.grey;
    }

    return Chip(
      label: Text(status, style: const TextStyle(color: Colors.white)),
      backgroundColor: chipColor,
    );
  }

  Future<void> _showUpdateStatusDialog(BuildContext context, String orderId, String currentStatus) async {
    String newStatus = currentStatus; // Initialize with the current status

    await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Update Order Status'),
          content: StatefulBuilder(  // Use StatefulBuilder
            builder: (BuildContext context, StateSetter setState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  RadioListTile<String>(
                    title: const Text('Pending'),
                    value: 'Pending',
                    groupValue: newStatus,
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {  // Update state within the dialog
                          newStatus = value;
                        });
                      }
                    },
                  ),
                  RadioListTile<String>(
                    title: const Text('Processing'),
                    value: 'Processing',
                    groupValue: newStatus,
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          newStatus = value;
                        });
                      }
                    },
                  ),
                  RadioListTile<String>(
                    title: const Text('Shipped'),
                    value: 'Shipped',
                    groupValue: newStatus,
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          newStatus = value;
                        });
                      }
                    },
                  ),
                  RadioListTile<String>(
                    title: const Text('Delivered'),
                    value: 'Delivered',
                    groupValue: newStatus,
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          newStatus = value;
                        });
                      }
                    },
                  ),
                  RadioListTile<String>(
                    title: const Text('Cancelled'),
                    value: 'Cancelled',
                    groupValue: newStatus,
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          newStatus = value;
                        });
                      }
                    },
                  ),
                ],
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context); // Close the dialog
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                // Update the order status in Firestore
                try {
                  await _firestore.collection('orders').doc(orderId).update({'status': newStatus});
                  Navigator.pop(context); // Close the dialog
                } catch (e) {
                  // Handle error
                  print('Error updating status: $e');
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Failed to update status: ${e.toString()}')),
                  );
                }
              },
              child: const Text('Update'),
            ),
          ],
        );
      },
    );
  }
}