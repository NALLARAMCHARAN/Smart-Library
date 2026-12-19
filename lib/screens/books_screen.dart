
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../database/database_helper.dart';

class BooksScreen extends StatefulWidget {
  const BooksScreen({super.key});

  @override
  State<BooksScreen> createState() => _BooksScreenState();
}

class _BooksScreenState extends State<BooksScreen> {
  final search = TextEditingController();
  List<Map<String, dynamic>> rows = [];

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    rows = await DatabaseHelper.instance.books(search: search.text);
    if (mounted) setState(() {});
  }

  Future<void> edit([Map<String, dynamic>? b]) async {
    final code = TextEditingController(text: b?['book_code'] ?? '');
    final title = TextEditingController(text: b?['title'] ?? '');
    final author = TextEditingController(text: b?['author'] ?? '');
    final qty = TextEditingController(
      text: '${b?['total_copies'] ?? 1}',
    );

    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(b == null ? 'Add book' : 'Edit book'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: code,
                decoration: const InputDecoration(labelText: 'Book code'),
              ),
              TextField(
                controller: title,
                decoration: const InputDecoration(labelText: 'Title'),
              ),
              TextField(
                controller: author,
                decoration: const InputDecoration(labelText: 'Author'),
              ),
              TextField(
                controller: qty,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Total copies'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (ok != true ||
        title.text.trim().isEmpty ||
        code.text.trim().isEmpty) {
      return;
    }

    final total = int.tryParse(qty.text) ?? 0;
    if (total < 1) return;

    try {
      await DatabaseHelper.instance.saveBook(
        {
          'book_code': code.text.trim(),
          'title': title.text.trim(),
          'author': author.text.trim(),
          'total_copies': total,
          'available_copies': b == null
              ? total
              : ((b['available_copies'] as int) +
                  (total - (b['total_copies'] as int))),
        },
        id: b?['id'],
      );
      await load();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not save book: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => edit(),
        icon: const Icon(Icons.add),
        label: const Text('Add book'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: TextField(
              controller: search,
              onChanged: (_) => load(),
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search title, author or book code',
              ),
            ),
          ),
          Expanded(
            child: rows.isEmpty
                ? const Center(child: Text('No books found'))
                : ListView.builder(
                    itemCount: rows.length,
                    itemBuilder: (context, index) {
                      final b = rows[index];

                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        child: ListTile(
                          title: Text(
                            '${b['title']}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(
                            '${b['author']} • ${b['available_copies']} available / ${b['total_copies']}',
                          ),
                          leading: const Icon(
                            Icons.menu_book,
                            color: Color(0xFF1596A6),
                          ),
                          trailing: PopupMenuButton<String>(
                            onSelected: (value) {
                              if (value == 'edit') edit(b);

                              if (value == 'qr') {
                                showDialog(
                                  context: context,
                                  builder: (_) => AlertDialog(
                                    title: Text('${b['book_code']} QR'),
                                    content: QrImageView(
                                      data: 'BOOK:${b['book_code']}',
                                      size: 190,
                                    ),
                                  ),
                                );
                              }
                            },
                            itemBuilder: (_) => const [
                              PopupMenuItem(
                                value: 'edit',
                                child: Text('Edit'),
                              ),
                              PopupMenuItem(
                                value: 'qr',
                                child: Text('Show QR'),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
