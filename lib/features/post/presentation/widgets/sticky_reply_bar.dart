import 'dart:io';
import 'package:enefty_icons/enefty_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/shared/model/post_model.dart';
import '../../../../core/shared/widgets/dialogs/media_picker_fulldialog.dart';
import '../../data/models/ui/upload_reply_model.dart';
import '../bloc/post_bloc.dart';

/// Text controller that highlights hashtags (#) and mentions (@) in real-time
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

class StickyPostReplyBar extends StatefulWidget {
  final PostModel postModel;
  final Function(String text, File? imageFile) onSendReply;

  const StickyPostReplyBar({
    super.key,
    required this.onSendReply,
    required this.postModel,
  });

  @override
  State<StickyPostReplyBar> createState() => _StickyPostReplyBarState();
}

class _StickyPostReplyBarState extends State<StickyPostReplyBar> {
  late final HighlightTextEditingController _controller;
  final FocusNode _focusNode = FocusNode();
  final LayerLink _layerLink = LayerLink();

  File? _selectedImage;
  bool _isExpanded = false;

  OverlayEntry? _overlayEntry;
  int _triggerIndex = -1;
  bool _isMention = false;
  List<String> _filteredSuggestions = [];

  // Mock data sources for mention/hashtag auto-complete
  final List<String> _dummyUsers = ['Nara'];
  final List<String> _dummyTags = [
    'flutter',
    'dart',
    'coding',
    'tech',
    'mobile',
  ];

  @override
  void initState() {
    super.initState();
    _controller = HighlightTextEditingController(
      highlightStyle: const TextStyle(
        fontWeight: FontWeight.bold,
        color: Color(0xFF2563EB),
      ),
    );

    _focusNode.addListener(() {
      if (_focusNode.hasFocus && !_isExpanded) {
        setState(() => _isExpanded = true);
      }
    });

    _controller.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _removeOverlay();
    _controller.removeListener(_onTextChanged);
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    setState(() {}); // Trigger rebuild to update Send button enabled state

    final text = _controller.text;
    final selection = _controller.selection;

    if (!selection.isValid || !selection.isCollapsed) {
      _removeOverlay();
      return;
    }

    final cursorPosition = selection.baseOffset;
    if (cursorPosition <= 0) {
      _removeOverlay();
      return;
    }

    final textBeforeCursor = text.substring(0, cursorPosition);
    final lastSymbolIndex = textBeforeCursor.lastIndexOf(RegExp(r'[@#]'));

    if (lastSymbolIndex != -1) {
      final symbol = textBeforeCursor[lastSymbolIndex];
      final query = textBeforeCursor.substring(lastSymbolIndex + 1);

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
    final text = _controller.text;
    final cursorPosition = _controller.selection.baseOffset;

    final safeTriggerIndex = _triggerIndex.clamp(0, text.length);
    final safeCursorPosition = cursorPosition.clamp(
      safeTriggerIndex,
      text.length,
    );

    final prefix = text.substring(0, safeTriggerIndex + 1);
    final suffix = text.substring(safeCursorPosition);

    final newText = '$prefix$suggestion $suffix';
    final newOffset = safeTriggerIndex + 1 + suggestion.length + 1;

    _controller.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: newOffset),
    );

    _removeOverlay();
  }

  OverlayEntry _createOverlayEntry() {
    return OverlayEntry(
      builder: (context) {
        return Positioned(
          width: MediaQuery.of(context).size.width - 24,
          child: CompositedTransformFollower(
            link: _layerLink,
            showWhenUnlinked: false,
            offset: const Offset(0, -140),
            child: Material(
              elevation: 8,
              borderRadius: BorderRadius.circular(12),
              color: Theme.of(context).colorScheme.surfaceContainerHigh,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 130),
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
                        size: 16,
                      ),
                      title: Text(_isMention ? '@$item' : '#$item'),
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

  Future<void> _pickImage(File? file) async {
    if (file != null) {
      setState(() {
        _selectedImage = File(file.path);
        _isExpanded = true;
      });
    }
  }

  void _removeImage() {
    setState(() => _selectedImage = null);
  }

  void _submitReply() {
    _removeOverlay();
    final text = _controller.text.trim();
    if (text.isEmpty && _selectedImage == null) return;

    widget.onSendReply(text, _selectedImage);

    // Reset input states
    _controller.clear();
    _focusNode.unfocus();
    setState(() {
      _selectedImage = null;
      _isExpanded = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).primaryColor;
    final canSubmit =
        _controller.text.trim().isNotEmpty || _selectedImage != null;

    return SizedBox(
      width: double
          .infinity, // Solves unbounded width errors from parent constraints
      child: CompositedTransformTarget(
        link: _layerLink,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          padding: EdgeInsets.only(
            left: 12.0,
            right: 12.0,
            top: 10.0,
            bottom: MediaQuery.of(context).viewInsets.bottom + 10.0,
          ),
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            border: Border(
              top: BorderSide(
                color: Theme.of(context).dividerColor,
                width: 0.5,
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha((255 * 0.4).toInt()),
                blurRadius: 8,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Attached Image Preview Thumbnail
                if (_selectedImage != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12.0),
                          child: Image.file(
                            _selectedImage!,
                            height: 90,
                            width: 90,
                            fit: BoxFit.cover,
                          ),
                        ),
                        Positioned(
                          top: 4,
                          right: 4,
                          child: GestureDetector(
                            onTap: _removeImage,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: Color(0x99000000),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.close,
                                size: 14,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                // 2. Input Control Row
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    // Media Picker Trigger
                    IconButton(
                      onPressed: () =>
                          showFullMediaPickerDialog(context, _pickImage),
                      icon: const Icon(EneftyIcons.gallery_outline),
                      color: primaryColor,
                      iconSize: 22,
                      padding: const EdgeInsets.all(8),
                      constraints: const BoxConstraints(),
                    ),
                    const SizedBox(width: 8),

                    // Expandable Multi-line Text Input (Uses remaining space)
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        focusNode: _focusNode,
                        minLines: 1,
                        maxLines: _isExpanded ? 4 : 1,
                        textCapitalization: TextCapitalization.sentences,
                        style: Theme.of(context).textTheme.bodyMedium,
                        decoration: InputDecoration(
                          hintText: "Post your reply...",
                          hintStyle: TextStyle(
                            color: Theme.of(context).hintColor,
                            fontSize: 14,
                          ),
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          fillColor: Theme.of(context)
                              .colorScheme
                              .surfaceContainerHigh
                              .withAlpha((255 * 0.5).toInt()),
                          filled: true,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),

                    // Submit Action Button (Intrinsic sizing)
                    SizedBox(
                      width: 70,
                      height: 30,
                      child: BlocConsumer<PostBloc, PostState>(
                        listener: (context, state) {
                          if (state is PostUploadSuccessState) {
                            if (canSubmit) {
                              _submitReply();
                            }
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Reply posted successfully!"),
                                duration: Duration(seconds: 2),
                              ),
                            );
                          } else if (state is PostUploadFailureState) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Failed to post reply."),
                                duration: Duration(seconds: 2),
                              ),
                            );
                          }
                        },
                        builder: (context, state) {
                          bool progress = state is PostUploadProgessState;
                          return ElevatedButton(
                            onPressed: () {
                              context.read<PostBloc>().add(
                                PostReplyUploadRequestedEvent(
                                  UploadReplyModel(
                                    text: _controller.text.trim(),
                                    file: _selectedImage,
                                    post_replying_to:
                                        widget.postModel.replaying_to == null
                                        ? [widget.postModel.user.username]
                                        : [
                                            ...widget.postModel.replaying_to!,
                                            widget.postModel.user.username,
                                          ],
                                    parentPostId: widget
                                        .postModel
                                        .post_id, // post id which going for parent id for reply
                                  ),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryColor,
                              disabledBackgroundColor: primaryColor.withAlpha(
                                (255 * 0.4).toInt(),
                              ),
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 10,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                            child: !progress
                                ? const Text(
                                    "Reply",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                    ),
                                  )
                                : SizedBox(height: 20, width: 20,child: CircularProgressIndicator()),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
