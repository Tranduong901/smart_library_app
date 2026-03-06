import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:smart_library_app/models/book_model.dart';
import 'package:smart_library_app/services/book_service.dart';

class BookDetailScreen extends StatefulWidget {
  final BookModel book;
  final bool isFromLibrary;

  const BookDetailScreen({super.key, required this.book, this.isFromLibrary = false});

  @override
  State<BookDetailScreen> createState() => _BookDetailScreenState();
}

class _BookDetailScreenState extends State<BookDetailScreen> {
  final BookService _bookService = BookService();
  final TextEditingController _notesController = TextEditingController();
  late bool _isInLibrary;

  @override
  void initState() {
    super.initState();
    _isInLibrary = widget.isFromLibrary;
    _notesController.text = widget.book.userNotes ?? '';
  }

  void _toggleLibrary() async {
    try {
      if (_isInLibrary) {
        await _bookService.deleteFromLibrary(widget.book.id);
        if (mounted) Navigator.pop(context);
      } else {
        await _bookService.saveToLibrary(widget.book);
        setState(() => _isInLibrary = true);
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã thêm vào thư viện!')));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Lỗi thao tác thư viện')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.book.title, style: const TextStyle(fontSize: 16)),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hero Animation cho ảnh bìa
            Center(
              child: Hero(
                tag: widget.book.id,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: CachedNetworkImage(
                    imageUrl: widget.book.imageUrl,
                    height: 300,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => const CircularProgressIndicator(),
                    errorWidget: (context, url, error) => const Icon(Icons.book, size: 100),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(widget.book.title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('Tác giả: ${widget.book.author}', style: TextStyle(fontSize: 18, color: Colors.grey[700])),
            if (widget.book.publishYear != null)
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text('Năm xuất bản: ${widget.book.publishYear}', style: const TextStyle(fontSize: 16)),
              ),
            const Divider(height: 40),
            const Text('Mô tả:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(widget.book.description, style: const TextStyle(fontSize: 16, height: 1.5)),
            
            if (_isInLibrary) ...[
              const Divider(height: 40),
              const Text('Ghi chú của tôi:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              TextField(
                controller: _notesController,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Nhập ghi chú cá nhân...',
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) {
                  // Cập nhật ghi chú lên Firestore (Debounce hoặc nút Save sẽ tốt hơn, ở đây cập nhật trực tiếp)
                  _bookService.updateBook(widget.book.id, BookModel(
                    id: widget.book.id,
                    title: widget.book.title,
                    author: widget.book.author,
                    imageUrl: widget.book.imageUrl,
                    description: widget.book.description,
                    userNotes: value,
                  ));
                },
              ),
            ],
            const SizedBox(height: 100), // Khoảng trống cho nút bấm
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _toggleLibrary,
        backgroundColor: _isInLibrary ? Colors.red : Colors.deepPurple,
        label: Text(_isInLibrary ? 'XÓA KHỎI THƯ VIỆN' : 'LƯU VÀO THƯ VIỆN', style: const TextStyle(color: Colors.white)),
        icon: Icon(_isInLibrary ? Icons.delete : Icons.bookmark_add, color: Colors.white),
      ),
    );
  }
}
