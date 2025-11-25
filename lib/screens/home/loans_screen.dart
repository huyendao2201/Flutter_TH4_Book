import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_book/models/loan.dart';
import 'package:flutter_book/providers/loan_provider.dart';
import 'package:flutter_book/providers/auth_provider.dart';
import 'package:intl/intl.dart';

class LoansScreen extends StatefulWidget {
  const LoansScreen({super.key});

  @override
  State<LoansScreen> createState() => _LoansScreenState();
}

class _LoansScreenState extends State<LoansScreen> {
  @override
  void initState() {
    super.initState();
    // Load user loans when screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final loanProvider = Provider.of<LoanProvider>(context, listen: false);
      if (authProvider.currentUser != null) {
        loanProvider.loadUserLoans(authProvider.currentUser!.id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LoanProvider>(
      builder: (context, loanProvider, _) {
        final activeLoans = loanProvider.activeLoans;
        final historyLoans = loanProvider.loanHistory;

        return DefaultTabController(
          length: 2,
          child: Scaffold(
            appBar: AppBar(
              title: const Text('Lịch sử mượn sách'),
              bottom: const TabBar(
                tabs: [
                  Tab(text: 'Đang mượn', icon: Icon(Icons.book)),
                  Tab(text: 'Lịch sử', icon: Icon(Icons.history)),
                ],
              ),
            ),
            body: loanProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : TabBarView(
                    children: [
                      _buildLoansList(activeLoans, isActive: true),
                      _buildLoansList(historyLoans, isActive: false),
                    ],
                  ),
          ),
        );
      },
    );
  }

  Widget _buildLoansList(List<Loan> loans, {required bool isActive}) {
    if (loans.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isActive ? Icons.book_outlined : Icons.history,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              isActive ? 'Chưa có sách đang mượn' : 'Chưa có lịch sử mượn sách',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Colors.grey[600],
                  ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: loans.length,
      itemBuilder: (context, index) {
        final loan = loans[index];
        // TODO: Fetch book details from provider
        final bookTitle = 'Book ${loan.bookId}';
        final bookAuthor = 'Author';

        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            bookTitle,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            bookAuthor,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: Colors.grey[600],
                                ),
                          ),
                        ],
                      ),
                    ),
                    _buildStatusChip(loan),
                  ],
                ),
                const Divider(height: 24),
                _buildDateRow(
                  'Ngày mượn',
                  DateFormat('dd/MM/yyyy').format(loan.borrowDate),
                ),
                const SizedBox(height: 8),
                _buildDateRow(
                  'Hạn trả',
                  DateFormat('dd/MM/yyyy').format(loan.dueDate),
                  isOverdue: loan.isOverdue,
                ),
                if (loan.returnDate != null) ...[
                  const SizedBox(height: 8),
                  _buildDateRow(
                    'Ngày trả',
                    DateFormat('dd/MM/yyyy').format(loan.returnDate!),
                  ),
                ],
                if (loan.isOverdue) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.red[50],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.warning, color: Colors.red, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'Quá hạn ${loan.daysOverdue} ngày',
                          style: const TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (isActive) ...[
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        _showReturnDialog(context, bookTitle, loan.id);
                      },
                      child: const Text('TRẢ SÁCH'),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatusChip(Loan loan) {
    Color color;
    String label;

    switch (loan.status) {
      case 'borrowed':
        color = loan.isOverdue ? Colors.red : Colors.blue;
        label = loan.isOverdue ? 'Quá hạn' : 'Đang mượn';
        break;
      case 'returned':
        color = Colors.green;
        label = 'Đã trả';
        break;
      default:
        color = Colors.grey;
        label = 'Không xác định';
        break;
    }

    return Chip(
      label: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
        ),
      ),
      backgroundColor: color,
      padding: EdgeInsets.zero,
    );
  }

  Widget _buildDateRow(String label, String date, {bool isOverdue = false}) {
    return Row(
      children: [
        SizedBox(
          width: 80,
          child: Text(
            label,
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 14,
            ),
          ),
        ),
        Text(
          date,
          style: TextStyle(
            fontWeight: FontWeight.w500,
            color: isOverdue ? Colors.red : null,
          ),
        ),
      ],
    );
  }

  void _showReturnDialog(BuildContext context, String bookTitle, String loanId) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Xác nhận trả sách'),
        content: Text('Bạn có muốn trả sách "$bookTitle" không?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(dialogContext);

              final authProvider = Provider.of<AuthProvider>(context, listen: false);
              final loanProvider = Provider.of<LoanProvider>(context, listen: false);

              if (authProvider.currentUser == null) return;

              final success = await loanProvider.returnBook(
                loanId,
                authProvider.currentUser!.id,
              );

              if (!context.mounted) return;

              if (success) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Trả sách thành công!'),
                    backgroundColor: Colors.green,
                  ),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(loanProvider.errorMessage ?? 'Có lỗi xảy ra'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: const Text('Xác nhận'),
          ),
        ],
      ),
    );
  }
}
