import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_i18n/utils/prefs_keys.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// Gerencia a localização do aplicativo, incluindo carregamento e troca de idiomas.
class LocalizationManager with ChangeNotifier {
  /// Código do idioma atual
  String languageCode = "en";
  
  /// Código do idioma padrão usado como fallback
  static const String defaultLanguageCode = "en";
  
  /// Lista de idiomas suportados
  static const List<String> supportedLanguages = ["en", "pt", "es"];
  
  /// Mapa que armazena as traduções para cada idioma
  final Map<String, Map<String, String>> _mapLanguages = {};
  
  /// Flag que indica se está carregando um arquivo de idioma
  bool _isLoading = false;

  /// Altera o idioma do aplicativo.
  /// Retorna true se a mudança for bem-sucedida, false caso contrário.
  Future<bool> setLanguage(String newCode) async {
    if (!supportedLanguages.contains(newCode)) {
      debugPrint('Idioma $newCode não é suportado');
      return false;
    }

    try {
      bool success = await loadLanguageFile(newCode);
      if (!success) {
        debugPrint('Falha ao carregar arquivo de idioma $newCode');
        return false;
      }

      await _saveLanguageCode(newCode);
      languageCode = newCode;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Erro ao mudar idioma: $e');
      return false;
    }
  }

  Future<void> _saveLanguageCode(String newCode) async {
    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    sharedPreferences.setString(PrefsKeys.language, newCode);
  }

  Future<void> loadLanguageCode() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? possibleLanguage = prefs.getString(PrefsKeys.language);

    if (possibleLanguage != null) {
      languageCode = possibleLanguage;
    } else {
      languageCode = defaultLanguageCode;
    }

    notifyListeners();
  }

  /// Carrega o arquivo de idioma do servidor.
  /// Retorna true se o carregamento for bem-sucedido, false caso contrário.
  Future<bool> getLanguageFromServer(String newCode) async {
    if (!supportedLanguages.contains(newCode)) {
      debugPrint('Idioma $newCode não é suportado');
      return false;
    }

    try {
      _isLoading = true;
      notifyListeners();

      debugPrint("${DateTime.now()} - Carregando idioma $newCode do servidor");
      String url =
          "https://gist.githubusercontent.com/Th-CL/f3084893c7635196bc38c7386d3d57f4/raw/e9999a8d3622ed26a86c5dddf140048a21f2f771/app_$newCode.json";

      final response = await http.get(Uri.parse(url)).timeout(
            const Duration(seconds: 10),
            onTimeout: () => throw TimeoutException('Tempo limite excedido'),
          );

      if (response.statusCode != 200) {
        throw HttpException('Erro ao carregar arquivo de idioma: ${response.statusCode}');
      }

      Map<String, dynamic> jsonResponse = json.decode(response.body);

      _mapLanguages[newCode] = jsonResponse.map(
        (key, value) => MapEntry(key, value.toString()),
      );

      await _saveLanguageFile(newCode);
      return true;
    } catch (e) {
      debugPrint('Erro ao carregar idioma do servidor: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _saveLanguageFile(String newCode) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setString(
      PrefsKeys().languageFile(newCode),
      json.encode(_mapLanguages[newCode]),
    );
  }

  /// Carrega o arquivo de idioma da memória, preferências ou servidor.
  /// Retorna true se o carregamento for bem-sucedido, false caso contrário.
  Future<bool> loadLanguageFile(String newCode) async {
    try {
      // Se já está em memória, retorna sucesso
      if (_mapLanguages[newCode] != null) {
        return true;
      }

      // Tenta carregar das preferências
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? cachedFile = prefs.getString(PrefsKeys().languageFile(newCode));
      
      if (cachedFile != null) {
        try {
          Map<String, dynamic> resultMap = json.decode(cachedFile);
          _mapLanguages[newCode] = resultMap.map(
            (key, value) => MapEntry(key, value.toString()),
          );
          return true;
        } catch (e) {
          debugPrint('Erro ao decodificar arquivo de idioma em cache: $e');
          // Se falhar ao decodificar o cache, remove-o
          await prefs.remove(PrefsKeys().languageFile(newCode));
        }
      }

      // Se não encontrou em cache, tenta carregar do servidor
      return await getLanguageFromServer(newCode);
    } catch (e) {
      debugPrint('Erro ao carregar arquivo de idioma: $e');
      return false;
    }
  }

  /// Obtém uma sentença traduzida.
  /// Se não encontrar no idioma atual, tenta usar o idioma padrão.
  /// Se não encontrar em nenhum, retorna a chave como fallback.
  String _getSentence(String keySentence) {
    try {
      // Tenta obter no idioma atual
      String? sentence = _mapLanguages[languageCode]?[keySentence];
      if (sentence != null && sentence.isNotEmpty) {
        return sentence;
      }

      // Se não encontrou e não é o idioma padrão, tenta no idioma padrão
      if (languageCode != defaultLanguageCode) {
        sentence = _mapLanguages[defaultLanguageCode]?[keySentence];
        if (sentence != null && sentence.isNotEmpty) {
          debugPrint('Usando tradução padrão para: $keySentence');
          return sentence;
        }
      }

      // Se não encontrou em nenhum lugar, usa a chave como fallback
      debugPrint('Tradução não encontrada para: $keySentence');
      return keySentence;
    } catch (e) {
      debugPrint('Erro ao obter tradução para: $keySentence - $e');
      return keySentence;
    }
  }

  String get clearBooksText => _getSentence("clearBooksText");
  String get languageText => _getSentence("languageText");
  String get clearButton => _getSentence("clearButton");
  String get defaultDeviceLanguageItem =>
      _getSentence("defaultDeviceLanguageItem");
  String get homeTitle => _getSentence("homeTitle");
  String get homeEmpty => _getSentence("homeEmpty");
  String get homeEmptyCall => _getSentence("homeEmptyCall");
}
