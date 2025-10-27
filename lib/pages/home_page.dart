import 'package:flutter/material.dart';
import '../data/firestore_service.dart';
import '../models/book.dart';
import 'add_edit_book_page.dart';
import 'book_details_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  void _showMsg(BuildContext ctx, String msg) {
    ScaffoldMessenger.of(ctx).clearSnackBars();
    ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _openAdd(BuildContext context) async {
    final res = await Navigator.push<Map<String, dynamic>?>(
      context,
      MaterialPageRoute(builder: (_) => const AddEditBookPage()),
    );
    if (res != null && res['ok'] == true) {
      _showMsg(
        context,
        res['op'] == 'create' ? 'Livro adicionado!' : 'Alterações salvas!',
      );
    }
  }

  Future<void> _openDetails(BuildContext context, Book book) async {
    final res = await Navigator.push<Map<String, dynamic>?>(
      context,
      MaterialPageRoute(builder: (_) => BookDetailsPage(book: book)),
    );
    if (res != null && res['ok'] == true) {
      final op = res['op'] as String?;
      if (op == 'update') _showMsg(context, 'Alterações salvas!');
      if (op == 'delete') _showMsg(context, 'Livro excluído.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Minha Biblioteca'),
        backgroundColor: Colors.indigo,
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 20,
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openAdd(context),
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<List<Book>>(
        stream: FirestoreService.instance.watchBooks(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Erro: ${snapshot.error}'));
          }

          final books = snapshot.data ?? [];
          if (books.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24.0),
                child: Text(
                  'Nenhum livro cadastrado. Toque em + para adicionar.',
                ),
              ),
            );
          }

          return ListView.separated(
            itemCount: books.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final b = books[i];
              return ListTile(
                title: Text(
                  b.titulo,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text('${b.autor} • ${b.genero} • ${b.ano}'),
                trailing: Text('${b.paginas} pág.'),
                onTap: () => _openDetails(context, b),
              );
            },
          );
        },
      ),
    );
  }
}
