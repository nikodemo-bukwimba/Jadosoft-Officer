import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/product_catalog_bloc.dart';
import '../bloc/product_catalog_event.dart';
import '../bloc/product_catalog_state.dart';
import '../../domain/usecases/create_product_catalog_usecase.dart';

enum ProductCatalogFormMode { create, edit }

class ProductCatalogFormPage extends StatefulWidget {
  final ProductCatalogFormMode mode;
  final String? id;

  const ProductCatalogFormPage({
    super.key,
    this.mode = ProductCatalogFormMode.create,
    this.id,
  });

  @override
  State<ProductCatalogFormPage> createState() => _ProductCatalogFormPageState();
}

class _ProductCatalogFormPageState extends State<ProductCatalogFormPage> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _skuController = TextEditingController();
  final _priceController = TextEditingController();
  final _currencyController = TextEditingController();
  final _categoryIdController = TextEditingController();
  final _categoryNameController = TextEditingController();
  final _imageUrlController = TextEditingController();
  bool _isAvailableValue = false;
  bool _isFeaturedValue = false;

  bool _isSubmitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _skuController.dispose();
    _priceController.dispose();
    _currencyController.dispose();
    _categoryIdController.dispose();
    _categoryNameController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isCreate = widget.mode == ProductCatalogFormMode.create;

    return Scaffold(
      appBar: AppBar(
        title: Text(isCreate ? 'New Products' : 'Edit Products'),
      ),
      body: BlocListener<ProductCatalogBloc, ProductCatalogState>(
        listener: (context, state) {
          if (state is ProductCatalogOperationSuccess) {
            setState(() => _isSubmitting = false);
            Navigator.of(context).pop(true);
          }
          if (state is ProductCatalogFailure) {
            setState(() => _isSubmitting = false);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Theme.of(context).colorScheme.error,
              ),
            );
          }
        },
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Name',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.text,

                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.text,

                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _skuController,
                  decoration: const InputDecoration(
                    labelText: 'Sku',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.text,

                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _priceController,
                  decoration: const InputDecoration(
                    labelText: 'Price',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),

                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _currencyController,
                  decoration: const InputDecoration(
                    labelText: 'Currency',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.text,

                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _categoryIdController,
                  decoration: const InputDecoration(
                    labelText: 'Category Id',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.text,

                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _categoryNameController,
                  decoration: const InputDecoration(
                    labelText: 'Category Name',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.text,

                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _imageUrlController,
                  decoration: const InputDecoration(
                    labelText: 'Image Url',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.text,

                ),
                const SizedBox(height: 16),
                SwitchListTile(
                  title: const Text('Is Available'),
                  value: _isAvailableValue,
                  onChanged: (v) => setState(() => _isAvailableValue = v),
                ),
                const SizedBox(height: 16),
                SwitchListTile(
                  title: const Text('Is Featured'),
                  value: _isFeaturedValue,
                  onChanged: (v) => setState(() => _isFeaturedValue = v),
                ),
                const SizedBox(height: 16),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _isSubmitting ? null : _submit,
                  child: _isSubmitting
                      ? const SizedBox(
                          height: 20, width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(isCreate ? 'Create Products' : 'Save Changes'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);

    context.read<ProductCatalogBloc>().add(
      ProductCatalogCreateRequested(
        CreateProductCatalogParams(
        name: _nameController.text,
        description: _descriptionController.text,
        sku: _skuController.text,
        price: double.tryParse(_priceController.text) ?? 0.0,
        currency: _currencyController.text,
        categoryId: _categoryIdController.text,
        categoryName: _categoryNameController.text,
        imageUrl: _imageUrlController.text,
        isAvailable: _isAvailableValue,
        isFeatured: _isFeaturedValue,
        ),
      ),
    );
  }
}
