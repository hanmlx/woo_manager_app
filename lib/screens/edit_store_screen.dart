import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/store_config.dart';
import '../utils/app_localizations.dart';
import 'qr_scan_screen.dart';

class EditStoreScreen extends StatefulWidget {
  final StoreConfig store;

  const EditStoreScreen({super.key, required this.store});

  @override
  State<EditStoreScreen> createState() => _EditStoreScreenState();
}

class _EditStoreScreenState extends State<EditStoreScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _urlController;
  late final TextEditingController _keyController;
  late final TextEditingController _secretController;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.store.name);
    _urlController = TextEditingController(text: widget.store.url);
    _keyController = TextEditingController(text: widget.store.consumerKey);
    _secretController = TextEditingController(text: widget.store.consumerSecret);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _urlController.dispose();
    _keyController.dispose();
    _secretController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.get('editStore')),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionTitle(AppLocalizations.get('storeInfo')),
              const SizedBox(height: 16),
              _buildNameField(),
              const SizedBox(height: 16),
              _buildUrlField(),
              const SizedBox(height: 8),
              _buildScanQRButton(),
              const SizedBox(height: 16),
              _buildSectionTitle(AppLocalizations.get('apiConfig')),
              const SizedBox(height: 16),
              _buildKeyField(),
              const SizedBox(height: 16),
              _buildSecretField(),
              const SizedBox(height: 24),
              _buildSaveButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Colors.blue,
        ),
      ),
    );
  }

  Widget _buildNameField() {
    return TextFormField(
      controller: _nameController,
      decoration: InputDecoration(
        labelText: AppLocalizations.get('storeName'),
        hintText: '例如: 主店',
        prefixIcon: const Icon(Icons.store),
        border: const OutlineInputBorder(),
      ),
      textInputAction: TextInputAction.next,
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return AppLocalizations.get('pleaseEnterStoreName');
        }
        return null;
      },
    );
  }

  Widget _buildUrlField() {
    return TextFormField(
      controller: _urlController,
      decoration: InputDecoration(
        labelText: AppLocalizations.get('siteUrl'),
        hintText: 'https://example.com',
        prefixIcon: const Icon(Icons.link),
        border: const OutlineInputBorder(),
      ),
      keyboardType: TextInputType.url,
      textInputAction: TextInputAction.next,
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return AppLocalizations.get('pleaseEnterSiteUrl');
        }
        return null;
      },
    );
  }

  Widget _buildKeyField() {
    return TextFormField(
      controller: _keyController,
      decoration: InputDecoration(
        labelText: AppLocalizations.get('consumerKey'),
        hintText: 'ck_xxxxxxxxxxxxx',
        prefixIcon: const Icon(Icons.key),
        border: const OutlineInputBorder(),
      ),
      textInputAction: TextInputAction.next,
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return AppLocalizations.get('pleaseEnterConsumerKey');
        }
        return null;
      },
    );
  }

  Widget _buildSecretField() {
    return TextFormField(
      controller: _secretController,
      decoration: InputDecoration(
        labelText: AppLocalizations.get('consumerSecret'),
        hintText: 'cs_xxxxxxxxxxxxx',
        prefixIcon: const Icon(Icons.security),
        border: const OutlineInputBorder(),
      ),
      obscureText: true,
      textInputAction: TextInputAction.done,
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return AppLocalizations.get('pleaseEnterConsumerSecret');
        }
        return null;
      },
    );
  }

  Widget _buildScanQRButton() {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: _scanQRCode,
        icon: const Icon(Icons.qr_code_scanner),
        label: Text(AppLocalizations.get('scanQRCodeBtn')),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }

  Future<void> _scanQRCode() async {
    final result = await Navigator.push<Map<String, String>>(
      context,
      MaterialPageRoute(builder: (context) => const QRScanScreen()),
    );

    if (result != null && mounted) {
      setState(() {
        if (result['name'] != null && result['name']!.isNotEmpty) {
          _nameController.text = result['name']!;
        }
        if (result['url'] != null && result['url']!.isNotEmpty) {
          _urlController.text = result['url']!;
        }
        if (result['consumer_key'] != null && result['consumer_key']!.isNotEmpty) {
          _keyController.text = result['consumer_key']!;
        }
        if (result['consumer_secret'] != null && result['consumer_secret']!.isNotEmpty) {
          _secretController.text = result['consumer_secret']!;
        }
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.get('scanSuccess')),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: _isLoading ? null : _saveStore,
        icon: _isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : const Icon(Icons.save),
        label: Text(AppLocalizations.get('save')),
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }

  Future<void> _saveStore() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    final appProvider = context.read<AppProvider>();
    final updatedStore = widget.store.copyWith(
      name: _nameController.text.trim(),
      url: _urlController.text.trim(),
      consumerKey: _keyController.text.trim(),
      consumerSecret: _secretController.text.trim(),
    );

    final success = await appProvider.updateStore(updatedStore);

    if (mounted) {
      setState(() {
        _isLoading = false;
      });

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.get('storeUpdated')),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(appProvider.errorMessage ?? AppLocalizations.get('saveFailed')),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
