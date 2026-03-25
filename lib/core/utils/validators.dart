class Validators {
  static String? required(String? value, {String fieldName = 'Campo'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName é obrigatório.';
    }
    return null;
  }

  static String? email(String? value) {
    final requiredError = required(value, fieldName: 'E-mail');
    if (requiredError != null) {
      return requiredError;
    }

    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!emailRegex.hasMatch(value!.trim())) {
      return 'Informe um e-mail válido.';
    }

    return null;
  }

  static String? password(String? value) {
    final requiredError = required(value, fieldName: 'Senha');
    if (requiredError != null) {
      return requiredError;
    }

    if (value!.trim().length < 6) {
      return 'A senha deve ter pelo menos 6 caracteres.';
    }

    return null;
  }

  static String? quantity(String? value) {
    final requiredError = required(value, fieldName: 'Quantidade');
    if (requiredError != null) {
      return requiredError;
    }

    final quantity = int.tryParse(value!.trim());
    if (quantity == null || quantity < 0) {
      return 'Use um número inteiro maior ou igual a zero.';
    }

    return null;
  }
}
