import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class SearchBarWidget extends StatefulWidget {
  final FocusNode? focusNode;
  final TextEditingController? controller;
  final Function(String)? onChanged;

  const SearchBarWidget({
    super.key,
    this.focusNode,
    this.controller,
    this.onChanged,
  });

  @override
  State<SearchBarWidget> createState() => _SearchBarWidgetState();
}

class _SearchBarWidgetState extends State<SearchBarWidget> {
  late final TextEditingController _internalController;

  @override
  void initState() {
    super.initState();
    // Si un controller est fourni, on l'utilise, sinon on crée un interne
    _internalController = widget.controller ?? TextEditingController();
  }

  @override
  void dispose() {
    if (widget.controller == null) {
      _internalController.dispose(); // Ne dispose pas si c’est externe
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.location_on_outlined, color: Colors.indigo, size: 26),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _internalController,
              focusNode: widget.focusNode,
              style: const TextStyle(fontSize: 16),
              decoration: const InputDecoration(
                hintText: "Rechercher une catégorie (ex: studio, maison...)",
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.symmetric(vertical: 8),
              ),
              onChanged: widget.onChanged,
              onSubmitted: (value) => _goToSearch(context, value),
            ),
          ),
          Container(
            height: size.height * 0.05,
            width: size.height * 0.05,
            decoration: const BoxDecoration(
              color: Colors.indigo,
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: const Icon(Icons.search, color: Colors.white, size: 22),
              onPressed: () => _goToSearch(context, _internalController.text),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ),
        ],
      ),
    );
  }

  void _goToSearch(BuildContext context, String query) {
    final value = query.trim();
    if (value.isEmpty) return;
    context.push('/search?q=$value');
  }
}
