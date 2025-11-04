import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controller/localization_manager.dart';

class LanguageSelector extends StatelessWidget {
  final Map<String, String> languages = const {
    'pt': 'Português',
    'en': 'English',
    'es': 'Español',
  };

  const LanguageSelector({super.key});

  @override
  Widget build(BuildContext context) {
    final localizationManager = Provider.of<LocalizationManager>(context);
    return SizedBox(
      width: 180, // Defina uma largura fixa ou use Expanded/Flexible no contexto correto
      child: DropdownButton<String>(
        value: localizationManager.languageCode,
        icon: const Icon(Icons.language, color: Colors.white),
        dropdownColor: Colors.black87,
        underline: Container(height: 0),
        style: const TextStyle(color: Colors.white),
        isExpanded: true,
        items: languages.entries
            .map((entry) => DropdownMenuItem<String>(
                  value: entry.key,
                  child: Text(entry.value),
                ))
            .toList(),
        onChanged: (String? newLang) {
          if (newLang != null) {
            localizationManager.setLanguage(newLang);
          }
        },
      ),
    );
  }
}
