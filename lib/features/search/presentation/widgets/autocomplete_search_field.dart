import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../data/models/domain/suggetion_model.dart';

class AutocompleteSearchField extends StatelessWidget {
  final String initalText;
  final Function(String value) onChange;
  final List<SuggetionModel> suggetions;
  final Function(String value) onSearchClick;
  const AutocompleteSearchField({
    super.key,
    this.initalText = "",
    required this.onChange,
    required this.suggetions,
    required this.onSearchClick,
  });

  @override
  Widget build(BuildContext context) {
    return Autocomplete<SuggetionModel>(
      initialValue: TextEditingValue(text: initalText),
      fieldViewBuilder:
          (context, textEditingController, focusNode, onFieldSubmitted) {
            return TextField(
              controller: textEditingController,
              focusNode: focusNode,
              onChanged: onChange,
              onSubmitted: (value) {
                onFieldSubmitted();
                onSearchClick(value);
              },
              decoration: InputDecoration(
                hintText: "Search People, Topics",
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(horizontal: 4.0),
                fillColor: Theme.of(
                  context,
                ).primaryColor.withValues(alpha: .01),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                suffixIcon: IconButton(
                  onPressed: () => onSearchClick(textEditingController.text),
                  icon: Icon(Icons.search),
                ),
              ),
            );
          },
      optionsBuilder: (TextEditingValue textEditingValue) {
        return suggetions;
      },
      optionsViewBuilder:
          (context, onSelected, Iterable<SuggetionModel> options) {
            return Material(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: options.length,
                itemBuilder: (context, index) {
                  final option = options.elementAt(index);

                  return ListTile(
                    title: Text("@${option.username}"),
                    subtitle: Text(option.name.toString()),
                    leading: CircleAvatar(
                      backgroundImage: CachedNetworkImageProvider(
                        option.profile_img_url,
                      ),
                    ),
                    onTap: () => onSelected(option),
                  );
                },
              ),
            );
          },
      displayStringForOption: (option) => option.username,
    );
  }
}
