import 'package:projeto_gemini/Endereco.dart';
import 'package:projeto_gemini/ConsultaCep.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Consulta CEP',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const Home(title: 'Consultando CEP'),
    );
  }
}

class Home extends StatefulWidget {
  const Home({super.key, required this.title});

  final String title;

  @override
  State<Home> createState() => _HomePageState();
}

class _HomePageState extends State<Home> {
  final TextEditingController _controller = TextEditingController();
  Endereco? _endereco;
  String? _error;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              decoration: const InputDecoration(labelText: 'Digite o CEP'),
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                CepInputFormatter(),
              ],
            ),
            ElevatedButton(
              onPressed: () async {
                try {
                  final endereco = await ConsultaCep.fetchCep(_controller.text);
                  setState(() {
                    _endereco = endereco;
                    _error = null;
                  });
                } catch (e) {
                  setState(() {
                    _endereco = null;
                    _error = e.toString();
                  });
                }
              },
              child: const Text('Consultar'),
            ),
            if (_endereco != null) ...[
              Text('CEP: ${_endereco!.cep}'),
              Text('Logradouro: ${_endereco!.logradouro}'),
              Text('Bairro: ${_endereco!.bairro}'),
              Text('Localidade: ${_endereco!.localidade}'),
              Text('UF: ${_endereco!.uf}'),
            ],
            if (_error != null) ...[
              Text('Erro: $_error', style: const TextStyle(color: Colors.red)),
            ],
          ],
        ),
      ),
    );
  }
}

class CepInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    final capped = digits.length > 8 ? digits.substring(0, 8) : digits;

    String masked;
    if (capped.length <= 5) {
      masked = capped;
    } else {
      masked = '${capped.substring(0, 5)}-${capped.substring(5)}';
    }

    return TextEditingValue(
      text: masked,
      selection: TextSelection.collapsed(offset: masked.length),
    );
  }
}
