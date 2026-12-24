import 'package:flutter/material.dart';
import 'package:supabase/supabase.dart' show AuthException;

import '../services/account.dart';

class AccountScreen extends StatefulWidget {
  final bool change;
  const AccountScreen({super.key, this.change = false});
  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final username = TextEditingController(text: 'admin');
  final password = TextEditingController();
  final next = TextEditingController();
  final confirm = TextEditingController();
  bool setup = false, busy = false, visible = false;
  String? message;
  @override
  void dispose() {
    for (final c in [username, password, next, confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  void switchMode(bool create, {String? notice}) {
    setState(() {
      setup = create;
      username.text = create ? Account.adminEmail : 'admin';
      password.clear();
      next.clear();
      confirm.clear();
      message = notice;
      visible = false;
    });
  }

  Future<void> submit() async {
    if (busy) return;
    setState(() {
      busy = true;
      message = null;
    });
    try {
      if (!setup &&
          !widget.change &&
          username.text.trim() == 'admin' &&
          password.text == 'admin') {
        switchMode(true);
        return;
      }
      if (setup || widget.change) {
        if (next.text.length < 8 || next.text != confirm.text) {
          setState(
            () => message = 'Saisissez deux mots de passe identiques de 8 caractères minimum.',
          );
          return;
        }
      }
      if (widget.change) {
        await Account.change(password.text, next.text);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Mot de passe modifié.')),
          );
          Navigator.pop(context);
        }
        return;
      }
      var email = username.text.trim().toLowerCase();
      if (!setup && email == 'admin') {
        email = Account.adminEmail;
      }
      if (Account.adminEmail.isNotEmpty && email != Account.adminEmail) {
        setState(
          () => message = 'Utilisez le compte administrateur configuré.',
        );
        return;
      }
      if (!email.contains('@')) {
        setState(
          () => message =
              'Entrez votre e-mail Supabase ou configurez le premier accès.',
        );
        return;
      }
      if (setup) {
        await Account.register(email, next.text);
        if (mounted && !Account.signedIn.value) {
          switchMode(
            false,
            notice: 'Confirmez votre adresse par e-mail, puis connectez-vous avec admin et votre mot de passe.',
          );
        }
      } else {
        await Account.login(email, password.text);
      }
    } on AuthException catch (e) {
      if (mounted)
        setState(
          () => message = switch (e.code) {
            'email_not_confirmed' =>
              'Confirmez votre adresse e-mail avant de vous connecter.',
            'over_email_send_rate_limit' =>
              'Trop de demandes. Réessayez plus tard.',
            'weak_password' => 'Choisissez un mot de passe plus fort.',
            'same_password' => 'Choisissez un mot de passe différent.',
            _ =>
              setup
                  ? 'Inscription refusée. Vérifiez votre e-mail ou connectez-vous au compte existant.'
                  : 'Connexion refusée. Vérifiez vos identifiants et votre connexion.',
          },
        );
    } catch (_) {
      if (mounted)
        setState(() => message = 'Connexion à Supabase impossible. Réessayez.');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Widget secret(TextEditingController c, String label) => Padding(
    padding: const EdgeInsets.only(top: 14),
    child: TextField(
      controller: c,
      obscureText: !visible,
      enabled: !busy,
      enableSuggestions: false,
      autocorrect: false,
      onSubmitted: (_) => submit(),
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        prefixIcon: const Icon(Icons.lock_outline),
        suffixIcon: IconButton(
          tooltip: 'Afficher ou masquer',
          onPressed: () => setState(() => visible = !visible),
          icon: Icon(visible ? Icons.visibility_off : Icons.visibility),
        ),
      ),
    ),
  );
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: widget.change ? AppBar(title: const Text('Mot de passe')) : null,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset('assets/images/itstock_logo.png', width: 86),
                  const SizedBox(height: 16),
                  Text(
                    widget.change
                        ? 'Changer le mot de passe'
                        : setup
                        ? 'Premier accès'
                        : 'ITStock',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    setup
                        ? 'Créez votre compte Supabase. Confirmez le lien reçu par e-mail.'
                        : 'ENIAD Berkane',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 28),
                  if (!widget.change)
                    TextField(
                      controller: username,
                      readOnly: setup && Account.adminEmail.isNotEmpty,
                      enabled: !busy,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        labelText: setup
                            ? 'Adresse e-mail'
                            : 'Identifiant ou e-mail',
                        prefixIcon: const Icon(Icons.person_outline),
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  if (!setup)
                    secret(
                      password,
                      widget.change ? 'Mot de passe actuel' : 'Mot de passe',
                    ),
                  if (setup || widget.change) ...[
                    secret(next, 'Nouveau mot de passe'),
                    secret(confirm, 'Confirmer le mot de passe'),
                  ],
                  if (message != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 14),
                      child: Text(message!, textAlign: TextAlign.center),
                    ),
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: busy ? null : submit,
                      child: Text(
                        busy
                            ? 'Veuillez patienter…'
                            : widget.change
                            ? 'Enregistrer'
                            : setup
                            ? 'Créer mon compte'
                            : 'Se connecter',
                      ),
                    ),
                  ),
                  if (!widget.change)
                    TextButton(
                      onPressed: busy ? null : () => switchMode(!setup),
                      child: Text(
                        setup ? 'Retour à la connexion' : 'Premier accès',
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
