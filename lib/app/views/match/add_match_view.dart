import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_maps_webservice/places.dart';
import '../../controllers/match_controller.dart';
import '../widgets/custom_input.dart';

class AddMatchView extends StatelessWidget {
  final matchC = Get.put(MatchController());

  AddMatchView({super.key});

  @override
  Widget build(BuildContext context) {
    Theme.of(context);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Row 1: Create Match Label + Profile Icon
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Create Match", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                IconButton(
                  icon: const Icon(Icons.person),
                  onPressed: () => Get.toNamed('/profile'),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Row 2: Select Sport
            const Text("Select Sport", style: TextStyle(fontSize: 16)),
            const SizedBox(height: 8),
            Obx(() => Wrap(
              spacing: 12,
              children: matchC.sports.map((sport) {
                final isSelected = sport == matchC.selectedSport.value;
                return ChoiceChip(
                  label: Text(sport),
                  selected: isSelected,
                  onSelected: (_) => matchC.selectedSport.value = sport,
                  selectedColor: Colors.green.shade200,
                );
              }).toList(),
            )),

            const SizedBox(height: 16),

            // Row 3: Date and Time Inputs
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => matchC.pickDate(context),
                    child: CustomInput(
                      controller: matchC.dateController,
                      label: "Date",
                      enabled: false,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: () => matchC.pickTime(context),
                    child: CustomInput(
                      controller: matchC.timeController,
                      label: "Time",
                      enabled: false,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),
            const Text("Location", style: TextStyle(fontSize: 16)),
            const SizedBox(height: 8),
            TypeAheadField<PlacesSearchResult>(
              // Changed from textFieldConfiguration to textFieldConfiguration
              builder: (context, controller, focusNode) {
                return TextField(
                  controller: controller,
                  focusNode: focusNode,
                  decoration: InputDecoration(
                    hintText: "Search location...",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: matchC.locationController.text.isNotEmpty
                        ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        matchC.locationController.clear();
                        matchC.selectedLatLng.value = null;
                      },
                    )
                        : null,
                  ),
                );
              },
              suggestionsCallback: (pattern) async {
                await matchC.getLocationSuggestions(pattern);
                return matchC.locationSuggestions;
              },
              itemBuilder: (context, PlacesSearchResult suggestion) {
                return ListTile(
                  leading: const Icon(Icons.location_on),
                  title: Text(suggestion.name ?? ''),
                );
              }, onSelected: (PlacesSearchResult value) {
              matchC.selectLocation(value);
            },
            ),
            const SizedBox(height: 16),

            // Row 5: Description
            CustomInput(
              controller: matchC.descriptionController,
              label: "Description",
              maxLines: 3,
            ),

            const SizedBox(height: 16),

            // Row 6: Access Type
            const Text("Access", style: TextStyle(fontSize: 16)),
            Obx(() => Row(
              children: [
                Expanded(
                  child: RadioListTile<String>(
                    title: const Text("Friends"),
                    value: "friends",
                    groupValue: matchC.accessType.value,
                    onChanged: (value) => matchC.accessType.value = value!,
                  ),
                ),
                Expanded(
                  child: RadioListTile<String>(
                    title: const Text("Public"),
                    value: "public",
                    groupValue: matchC.accessType.value,
                    onChanged: (value) => matchC.accessType.value = value!,
                  ),
                ),
              ],
            )),

            const SizedBox(height: 16),

            // Row 7: Game Format
            const Text("Game Format", style: TextStyle(fontSize: 16)),
            const SizedBox(height: 8),
            Obx(() => Wrap(
              spacing: 12,
              children: matchC.formats.map((format) {
                final isSelected = format == matchC.selectedFormat.value;
                return ChoiceChip(
                  label: Text(format),
                  selected: isSelected,
                  onSelected: (_) => matchC.selectedFormat.value = format,
                  selectedColor: Colors.green.shade200,
                );
              }).toList(),
            )),

            const SizedBox(height: 24),

            // Row 8: Create Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: matchC.createMatch,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text("Create Match", style: TextStyle(fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
