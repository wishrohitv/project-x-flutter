import 'dart:io';

import 'package:enefty_icons/enefty_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/shared/widgets/dialogs/media_picker_fulldialog.dart';
import '../bloc/post_bloc.dart';
import '../../data/models/ui/upload_post_model.dart';
import '../widgets/recent_media_picker.dart';

/// Highlights hashtags (#word) and mentions (@word) on the fly
class HighlightTextEditingController extends TextEditingController {
  final TextStyle highlightStyle;

  HighlightTextEditingController({super.text, required this.highlightStyle});

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final List<InlineSpan> children = [];
    final RegExp pattern = RegExp(r'([#@][\w_]+)');

    text.splitMapJoin(
      pattern,
      onMatch: (Match match) {
        children.add(
          TextSpan(
            text: match[0],
            style: style?.merge(highlightStyle) ?? highlightStyle,
          ),
        );
        return '';
      },
      onNonMatch: (String nonMatch) {
        children.add(TextSpan(text: nonMatch, style: style));
        return '';
      },
    );

    return TextSpan(style: style, children: children);
  }
}

class UploadPostScreen extends StatefulWidget {
  const UploadPostScreen({super.key});

  @override
  State<UploadPostScreen> createState() => _UploadPostScreenState();
}

class _UploadPostScreenState extends State<UploadPostScreen> {
  late final HighlightTextEditingController _textController;

  File? _file;
  bool _isPublic = true;
  bool _isNsfw = false;

  // Overlay state for auto-complete
  OverlayEntry? _overlayEntry;
  final LayerLink _layerLink = LayerLink();

  // Dummy suggestion data (Replace with API or BLoC results)
  final List<String> _dummyUsers = ['Nara'];
  final List<String> _dummyTags = ['flutter', 'dart', 'coding', 'tech', 'uiux'];

  List<String> _filteredSuggestions = [];
  bool _isMention = false; // true if @, false if #
  int _triggerIndex = -1;

  @override
  void initState() {
    super.initState();
    _textController = HighlightTextEditingController(
      highlightStyle: const TextStyle(
        fontWeight: FontWeight.bold,
        color: Color(0xFF2563EB),
      ),
    );
    _textController.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _removeOverlay();
    _textController.removeListener(_onTextChanged);
    _textController.dispose();
    super.dispose();
  }

  void _selectFile(File selectedFile) {
    setState(() => _file = selectedFile);
  }

  // Detects @ and # while typing and manages suggestion overlay
  void _onTextChanged() {
    final text = _textController.text;
    final selection = _textController.selection;

    if (!selection.isValid || selection.isCollapsed == false) {
      _removeOverlay();
      return;
    }

    final cursorPosition = selection.baseOffset;
    if (cursorPosition <= 0) {
      _removeOverlay();
      return;
    }

    // Find the current active word up to the cursor
    final textBeforeCursor = text.substring(0, cursorPosition);
    final lastSymbolIndex = textBeforeCursor.lastIndexOf(RegExp(r'[@#]'));

    if (lastSymbolIndex != -1) {
      final symbol = textBeforeCursor[lastSymbolIndex];
      final query = textBeforeCursor.substring(lastSymbolIndex + 1);

      // Verify there are no spaces between symbol and current cursor position
      if (!query.contains(' ')) {
        _isMention = symbol == '@';
        _triggerIndex = lastSymbolIndex;

        final dataset = _isMention ? _dummyUsers : _dummyTags;
        _filteredSuggestions = dataset
            .where((item) => item.toLowerCase().contains(query.toLowerCase()))
            .toList();

        if (_filteredSuggestions.isNotEmpty) {
          _showOverlay();
          return;
        }
      }
    }

    _removeOverlay();
  }

  void _showOverlay() {
    _removeOverlay();
    _overlayEntry = _createOverlayEntry();
    Overlay.of(context).insert(_overlayEntry!);
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  void _applySuggestion(String suggestion) {
    final text = _textController.text;
    final cursorPosition = _textController.selection.baseOffset;

    final prefix = text.substring(0, _triggerIndex + 1);
    final suffix = text.substring(cursorPosition);

    final newText = '$prefix$suggestion $suffix';

    // Calculate the new cursor position using integer lengths
    final newOffset =
        _triggerIndex + 1 + suggestion.length + 1; // +1 for the space

    _textController.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: newOffset),
    );

    _removeOverlay();
  }

  OverlayEntry _createOverlayEntry() {
    return OverlayEntry(
      builder: (context) {
        return Positioned(
          width: MediaQuery.of(context).size.width - 32,
          child: CompositedTransformFollower(
            link: _layerLink,
            showWhenUnlinked: false,
            offset: const Offset(0, 48),
            child: Material(
              elevation: 8,
              borderRadius: BorderRadius.circular(12),
              color: Theme.of(context).colorScheme.surfaceContainerHigh,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 180),
                child: ListView.separated(
                  padding: EdgeInsets.zero,
                  shrinkWrap: true,
                  itemCount: _filteredSuggestions.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final item = _filteredSuggestions[index];
                    return ListTile(
                      dense: true,
                      leading: Icon(
                        _isMention
                            ? EneftyIcons.user_outline
                            : EneftyIcons.hashtag_outline,
                        size: 18,
                      ),
                      title: Text(
                        _isMention ? '@$item' : '#$item',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      onTap: () => _applySuggestion(item),
                    );
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _submitPost() {
    if (_textController.text.trim().isEmpty && _file == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add text or attach media.')),
      );
      return;
    }

    context.read<PostBloc>().add(
      PostUploadRequestedEvent(
        UploadPostModel(
          text: _textController.text.trim(),
          file: _file,
          isPublic: _isPublic,
          isNsfw: _isNsfw,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return BlocListener<PostBloc, PostState>(
      listener: (context, state) {
        if (state is PostUploadSuccessState) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Post published successfully')),
          );
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          }
        }
        if (state is PostUploadFailureState) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to publish post')),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text("Create Post", style: textTheme.headlineMedium),
          elevation: 0,
          actions: [
            BlocBuilder<PostBloc, PostState>(
              builder: (context, state) {
                // Using your exact state class name
                final isLoading = state is PostUploadProgessState;

                return Padding(
                  padding: const EdgeInsets.only(right: 16.0),
                  child: FilledButton(
                    onPressed: isLoading ? null : _submitPost,
                    style: FilledButton.styleFrom(
                      shape: const StadiumBorder(),
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                    ),
                    child: isLoading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            "Post",
                            style: textTheme.titleSmall?.copyWith(
                              color: Colors.white,
                            ),
                          ),
                  ),
                );
              },
            ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              // Config Controls (Visibility & NSFW Toggles)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 8.0,
                ),
                child: Row(
                  children: [
                    ChoiceChip(
                      avatar: Icon(
                        _isPublic
                            ? EneftyIcons.global_outline
                            : EneftyIcons.lock_2_outline,
                        size: 16,
                      ),
                      label: Text(_isPublic ? "Public" : "Private"),
                      selected: true,
                      onSelected: (_) {
                        setState(() => _isPublic = !_isPublic);
                      },
                      visualDensity: VisualDensity.compact,
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      avatar: Icon(
                        EneftyIcons.danger_outline,
                        size: 16,
                        color: _isNsfw ? theme.colorScheme.error : null,
                      ),
                      label: Text(
                        "NSFW 18+",
                        style: TextStyle(
                          color: _isNsfw ? theme.colorScheme.error : null,
                          fontWeight: _isNsfw
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                      selected: _isNsfw,
                      selectedColor: theme.colorScheme.errorContainer.withAlpha(
                        80,
                      ),
                      onSelected: (val) {
                        setState(() => _isNsfw = val);
                      },
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
              ),

              const Divider(height: 1),

              // Text Area inside LayerLink for overlay anchor
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: CompositedTransformTarget(
                    link: _layerLink,
                    child: TextField(
                      controller: _textController,
                      maxLength: 280,
                      maxLines: null,
                      expands: true,
                      style: textTheme.bodyLarge,
                      textAlignVertical: TextAlignVertical.top,
                      decoration: InputDecoration(
                        hintText:
                            "What's happening? Type # or @ for suggestions...",
                        hintStyle: textTheme.bodyLarge?.copyWith(
                          color: theme.hintColor,
                        ),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ),
              ),

              // Selected Image Preview
              if (_file != null) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 8.0,
                  ),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.file(
                            _file!,
                            height: 120,
                            width: 120,
                            fit: BoxFit.cover,
                          ),
                        ),
                        Positioned(
                          top: 6,
                          right: 6,
                          child: InkWell(
                            onTap: () => setState(() => _file = null),
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: Colors.black54,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                EneftyIcons.close_circle_outline,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],

              Padding(
                padding: const EdgeInsets.all(8.0),
                child: RecentMediaPicker(onSelected: _selectFile),
              ),
            ],
          ),
        ),

        // Bottom Action Toolbar
        bottomNavigationBar: Container(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).padding.bottom + 8,
            top: 8,
            left: 16,
            right: 16,
          ),
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(color: theme.dividerColor, width: 0.5),
            ),
          ),
          child: Row(
            children: [
              IconButton(
                onPressed: () async {
                  await showFullMediaPickerDialog(context, _selectFile);
                },
                icon: const Icon(EneftyIcons.gallery_outline),
                tooltip: "Add Photo",
              ),
              IconButton(
                onPressed: () {
                  final text = _textController.text;
                  _textController.text = '$text#';
                  _textController.selection = TextSelection.fromPosition(
                    TextPosition(offset: _textController.text.length),
                  );
                },
                icon: const Icon(EneftyIcons.hashtag_outline),
                tooltip: "Add Hashtag",
              ),
              IconButton(
                onPressed: () {
                  final text = _textController.text;
                  _textController.text = '$text@';
                  _textController.selection = TextSelection.fromPosition(
                    TextPosition(offset: _textController.text.length),
                  );
                },
                icon: const Icon(EneftyIcons.user_outline),
                tooltip: "Mention User",
              ),
            ],
          ),
        ),
      ),
    );
  }
}
