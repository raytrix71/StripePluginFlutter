# Stripe FlutterFlow Plugin

Plugin FlutterFlow permettant d'utiliser la [PaymentSheet Stripe](https://stripe.com/docs/payments/accept-a-payment?platform=mobile&ui=payment-sheet) en natif (iOS & Android) via des Method Channels.

## Fonctionnalités
- Initialisation du SDK Stripe avec clef publishable et compte connecté optionnel.
- Préparation et présentation de la PaymentSheet native.
- Support des clients (customer + ephemeral key), Apple Pay et Google Pay.
- Personnalisation simple (couleur du bouton principal).

## Installation rapide

1. Ajoutez le plugin à votre projet Flutter/FlutterFlow :

```yaml
dependencies:
  stripe_flutterflow:
    path: ../stripe_flutterflow
```

2. Assurez-vous d'avoir un backend qui crée un `PaymentIntent`, génère la `customer ephemeral key` et retourne les secrets nécessaires à l'app.

3. Initialisez Stripe dans votre code Flutter (par exemple dans une Action FlutterFlow personnalisée) :

```dart
await StripeFlutterflow.instance.initialize(
  publishableKey: 'pk_test_xxx',
  stripeAccountId: 'acct_xxx', // optionnel
);
```

4. Configurez puis présentez la PaymentSheet :

```dart
await StripeFlutterflow.instance.initPaymentSheet(
  paymentIntentClientSecret: clientSecretFromBackend,
  customerId: customerIdFromBackend,
  customerEphemeralKeySecret: ephemeralKeyFromBackend,
  merchantDisplayName: 'Ma Boutique FlutterFlow',
  allowsDelayedPaymentMethods: true,
  applePay: {
    'merchantId': 'merchant.com.exemple',
    'merchantCountryCode': 'FR',
  },
  googlePay: {
    'merchantCountryCode': 'FR',
    'environment': 'test', // 'production' pour la prod
  },
  appearance: {
    'primaryButtonColor': '#6750A4',
  },
);

try {
  final result = await StripeFlutterflow.instance.presentPaymentSheet();
  // result == PaymentSheetResult.completed | canceled | failed
} on PlatformException catch (error) {
  // Gérez les erreurs Stripe
}
```

## Paramètres disponibles

| Paramètre | Type | Description |
|-----------|------|-------------|
| `paymentIntentClientSecret` | `String` | Secret du PaymentIntent créé côté serveur. |
| `customerId` | `String?` | Identifiant Stripe du client (optionnel). |
| `customerEphemeralKeySecret` | `String?` | Ephemeral key pour le client (nécessaire si `customerId` est fourni). |
| `merchantDisplayName` | `String?` | Nom affiché dans la PaymentSheet. |
| `allowsDelayedPaymentMethods` | `bool` | Active les moyens de paiement différés. |
| `applePay` | `Map<String, dynamic>?` | `{ merchantId, merchantCountryCode, summaryItems[] }`. |
| `googlePay` | `Map<String, dynamic>?` | `{ merchantCountryCode, environment (test/production), billingAddressConfig{}, isEmailRequired }`. |
| `appearance` | `Map<String, dynamic>?` | Personnalisation simple. Support actuel : `primaryButtonColor` (hexadécimal). |

## Configuration Android

- Min SDK : 21.
- Le plugin dépend de `com.stripe:stripe-android:20.44.0`.
- Ajoutez votre configuration Google Pay (JSON) côté serveur Stripe si nécessaire.
- L'activité hôte doit hériter de `ComponentActivity` (c'est le cas de `FlutterActivity` par défaut).

## Configuration iOS

- iOS 13 minimum.
- Dépendance CocoaPods : `StripePaymentSheet ~> 23.25.0`.
- Activez Apple Pay (capability, certificats) et renseignez `merchantId`.
- Ajoutez éventuellement un `return_url` conforme (ex : `your_scheme://stripe-redirect`).

## Utilisation avec FlutterFlow

1. Créez un **Custom Action** qui encapsule les appels à `StripeFlutterflow.instance`.
2. Injectez les secrets provenant de votre backend via les paramètres de l'action.
3. Ajoutez la Custom Action aux événements souhaités (bouton de paiement, etc.).
4. Gérez le statut (`PaymentSheetResult`) pour afficher un succès, une annulation ou une erreur.

## Exemple

Un exemple Flutter minimal est disponible dans le dossier [`example`](example/lib/main.dart).

## Licence

Ce projet est distribué sous licence MIT. Voir [LICENSE](LICENSE).
