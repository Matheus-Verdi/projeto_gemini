import 'dart:io';
import 'dart:convert';

import 'package:projeto_gemini/Endereco.dart';

class ConsultaCep {
  static Future<Endereco> fetchCep(String cep) async { // Correção: String e async
    print("Processando...");
    await Future.delayed(const Duration(seconds: 5)); // Correção: await e Future

    final client = HttpClient();
    final req = await client.getUrl( // Correção: nome da variável para req
      Uri.parse('https://viacep.com.br/ws/$cep/json/'), // Correção: Uri (U maiúsculo)
    );
    
    final res = await req.close();
    final body = await res.transform(utf8.decoder).join();
    client.close();

    final data = jsonDecode(body) as Map<String, dynamic>;
    
    if (data.containsKey('erro')) {
      throw Exception('CEP não encontrado'); // Correção: Exception
    }
    
    return _paraResponse(body); // Correção: nome da função
  }

  static Endereco _paraResponse(String body) {
    final data = jsonDecode(body) as Map<String, dynamic>;
    return Endereco.fromJson(data);
  }
}