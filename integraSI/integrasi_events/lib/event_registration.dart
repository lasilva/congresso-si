import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

// Importe aqui o serviço de API para a comunicação
// import 'services/event_api_service.dart';

class EventRegistrationScreen extends StatefulWidget {
  const EventRegistrationScreen({Key? key}) : super(key: key);

  @override
  State<EventRegistrationScreen> createState() =>
      _EventRegistrationScreenState();
}

class _EventRegistrationScreenState extends State<EventRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();
  File? _logoImage;
  bool _isFree = true;
  bool _emitsCertificate = false;

  // Variáveis para armazenar os dados do formulário
  String _eventName = '';
  DateTime? _eventDate;
  TimeOfDay? _startTime;
  TimeOfDay? _endTime;
  String _location = ''; // Endereço completo
  String _responsible = '';
  int _workloadMinutes = 30; // Minuto
  String _summary = '';
  int _maxParticipants = 5;
  double _price = 0.0;

  // Controladores para campos de data e hora
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _startTimeController = TextEditingController();
  final TextEditingController _endTimeController = TextEditingController();
  final TextEditingController _workloadController =
      TextEditingController(text: '30');
  final TextEditingController _participantsController =
      TextEditingController(text: '5');
  final TextEditingController _priceController =
      TextEditingController(text: '0.00');

  @override
  void dispose() {
    _dateController.dispose();
    _startTimeController.dispose();
    _endTimeController.dispose();
    _workloadController.dispose();
    _participantsController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  // --- Funções de Seleção de Data/Hora ---

  Future<void> _selectDate(BuildContext context) async {
    final DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _eventDate ?? now,
      firstDate: now, // Critério de aceite: Não pode ser data passada
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null && picked != _eventDate) {
      setState(() {
        _eventDate = picked;
        _dateController.text = DateFormat('dd/MM/yyyy').format(picked);
      });
    }
  }

  Future<void> _selectTime(BuildContext context, bool isStart) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: isStart
          ? (_startTime ?? TimeOfDay.now())
          : (_endTime ?? TimeOfDay.now()),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startTime = picked;
          _startTimeController.text = picked.format(context);
        } else {
          _endTime = picked;
          _endTimeController.text = picked.format(context);
        }
      });
    }
  }

  // --- Função de Upload de Imagem ---

  Future<void> _pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _logoImage = File(pickedFile.path);
      });
    }
  }

  // --- Função de Submissão do Formulário ---

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      // Validação de horário de fim (Critério de aceite)
      if (_startTime != null && _endTime != null) {
        final startDateTime =
            DateTime(2000, 1, 1, _startTime!.hour, _startTime!.minute);
        final endDateTime =
            DateTime(2000, 1, 1, _endTime!.hour, _endTime!.minute);

        if (endDateTime
            .isBefore(startDateTime.add(const Duration(minutes: 30)))) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text(
                    'O horário de fim deve ser superior em pelo menos 30 minutos ao horário de início.')),
          );
          return;
        }
      }

      // Prepara os dados para envio (exemplo)
      final eventData = {
        'nome': _eventName,
        'data_realizacao': _eventDate != null
            ? DateFormat('yyyy-MM-dd').format(_eventDate!)
            : null,
        'horario_inicio': _startTime != null
            ? '${_startTime!.hour.toString().padLeft(2, '0')}:${_startTime!.minute.toString().padLeft(2, '0')}'
            : null,
        'horario_fim': _endTime != null
            ? '${_endTime!.hour.toString().padLeft(2, '0')}:${_endTime!.minute.toString().padLeft(2, '0')}'
            : null,
        'localizacao': _location,
        'responsavel': _responsible,
        'carga_horaria_minutos': _workloadMinutes,
        'emite_certificado': _emitsCertificate,
        // 'logo_path' será enviado separadamente ou como base64, ou o ID do upload
        'resumo': _summary.isEmpty
            ? 'Sem detalhes especificados'
            : _summary, // Critério de aceite: valor padrão
        'max_participantes': _maxParticipants,
        'gratuito': _isFree,
        'preco_ingresso': _price,
        'visibilidade': true, // Critério de aceite: visibilidade habilitada
      };

      // Aqui você chamaria o seu serviço de API
      // Ex: EventApiService().createEvent(eventData, _logoImage);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Dados prontos para envio: $eventData')),
      );
    }
  }

  // --- Widget Principal ---

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Novo Evento'),
        backgroundColor: Colors.blueAccent,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // Nome do Evento
              TextFormField(
                decoration:
                    const InputDecoration(labelText: 'Nome do Evento *'),
                onSaved: (value) => _eventName = value!,
                validator: (value) {
                  if (value == null || value.isEmpty || value.length < 3) {
                    return 'O nome deve ter pelo menos 3 caracteres.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Data de Realização
              TextFormField(
                controller: _dateController,
                readOnly: true,
                onTap: () => _selectDate(context),
                decoration: const InputDecoration(
                  labelText: 'Data de Realização *',
                  suffixIcon: Icon(Icons.calendar_today),
                ),
                validator: (value) {
                  if (_eventDate == null) {
                    return 'Selecione a data de realização.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Horário de Início e Fim
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _startTimeController,
                      readOnly: true,
                      onTap: () => _selectTime(context, true),
                      decoration: const InputDecoration(
                        labelText: 'Início *',
                        suffixIcon: Icon(Icons.access_time),
                      ),
                      validator: (value) {
                        if (_startTime == null) return 'Selecione o horário.';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _endTimeController,
                      readOnly: true,
                      onTap: () => _selectTime(context, false),
                      decoration: const InputDecoration(
                        labelText: 'Fim *',
                        suffixIcon: Icon(Icons.access_time),
                      ),
                      validator: (value) {
                        if (_endTime == null) return 'Selecione o horário.';
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Localização Completa
              TextFormField(
                decoration:
                    const InputDecoration(labelText: 'Localização Completa *'),
                maxLines: 2,
                onSaved: (value) => _location = value!,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'A localização é obrigatória e deve ser completa.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Responsável
              TextFormField(
                decoration:
                    const InputDecoration(labelText: 'Responsável pelo Evento'),
                onSaved: (value) => _responsible = value ?? '',
              ),
              const SizedBox(height: 16),

              // Carga Horária (em minutos)
              TextFormField(
                controller: _workloadController,
                decoration: const InputDecoration(
                    labelText: 'Carga Horária Total (min) *'),
                keyboardType: TextInputType.number,
                onSaved: (value) =>
                    _workloadMinutes = int.tryParse(value!) ?? 30,
                validator: (value) {
                  final minutes = int.tryParse(value ?? '0');
                  if (minutes == null || minutes < 30) {
                    return 'A carga horária mínima é de 30 minutos.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Máximo de Participantes
              TextFormField(
                controller: _participantsController,
                decoration: const InputDecoration(
                    labelText: 'Máximo de Participantes *'),
                keyboardType: TextInputType.number,
                onSaved: (value) =>
                    _maxParticipants = int.tryParse(value!) ?? 5,
                validator: (value) {
                  final count = int.tryParse(value ?? '0');
                  if (count == null || count < 5) {
                    return 'A quantidade mínima de participantes é 5.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Resumo do Evento
              TextFormField(
                decoration: const InputDecoration(
                    labelText: 'Resumo do Evento (Opcional)'),
                maxLines: 3,
                onSaved: (value) => _summary = value ?? '',
              ),
              const SizedBox(height: 16),

              // Certificado
              SwitchListTile(
                title: const Text('Emitir Certificado'),
                value: _emitsCertificate,
                onChanged: (bool value) {
                  setState(() {
                    _emitsCertificate = value;
                  });
                },
              ),

              // Gratuito / Preço
              SwitchListTile(
                title: const Text('Ingresso Gratuito'),
                value: _isFree,
                onChanged: (bool value) {
                  setState(() {
                    _isFree = value;
                    if (_isFree) {
                      _price = 0.0;
                      _priceController.text = '0.00';
                    }
                  });
                },
              ),

              if (!_isFree)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: TextFormField(
                    controller: _priceController,
                    decoration: const InputDecoration(
                        labelText: 'Preço do Ingresso (R\$) *'),
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    onSaved: (value) => _price =
                        double.tryParse(value!.replaceAll(',', '.')) ?? 0.0,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Informe o preço.';
                      }
                      return null;
                    },
                  ),
                ),

              // Logotipo do Evento
              const Text('Logotipo do Evento (Opcional)',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
              const SizedBox(height: 8),
              if (_logoImage != null)
                Image.file(
                  _logoImage!,
                  height: 100,
                  fit: BoxFit.contain,
                )
              else
                const Text('Nenhuma imagem selecionada.'),

              ElevatedButton.icon(
                onPressed: _pickImage,
                icon: const Icon(Icons.photo_library),
                label: const Text('Selecionar Logotipo'),
              ),

              const SizedBox(height: 32),

              // Botão de Cadastro
              ElevatedButton(
                onPressed: _submitForm,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Cadastrar Evento',
                    style: TextStyle(fontSize: 18)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
