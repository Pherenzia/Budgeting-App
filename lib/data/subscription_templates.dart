import 'package:budgeting_app/models/transaction.dart';
import 'package:budgeting_app/models/recurring_transaction.dart';

class SubscriptionTemplate {
  final String name;
  final double price;
  final TransactionCategory category;
  final String? note;

  const SubscriptionTemplate({
    required this.name,
    required this.price,
    required this.category,
    this.note,
  });

  RecurringTransaction toRecurringTransaction() {
    return RecurringTransaction(
      title: name,
      amount: price,
      type: TransactionType.expense,
      category: category,
      startDate: DateTime.now(),
      recurrenceType: RecurrenceType.monthly,
      recurrenceValue: 1, // 1st of the month
      note: note,
    );
  }
}

class SubscriptionProvider {
  final String name;
  final List<SubscriptionTemplate> subscriptions;

  const SubscriptionProvider({
    required this.name,
    required this.subscriptions,
  });
}

class SubscriptionCategory {
  final String name;
  final String icon;
  final List<SubscriptionProvider> providers;

  const SubscriptionCategory({
    required this.name,
    required this.icon,
    required this.providers,
  });
}

class SubscriptionTemplates {
  static const List<SubscriptionCategory> categories = [
    SubscriptionCategory(
      name: 'Streaming Services',
      icon: '📺',
      providers: [
        SubscriptionProvider(
          name: 'Netflix',
          subscriptions: [
            SubscriptionTemplate(
              name: 'Netflix',
              price: 15.49,
              category: TransactionCategory.entertainment,
            ),
            SubscriptionTemplate(
              name: 'Netflix (Basic)',
              price: 6.99,
              category: TransactionCategory.entertainment,
            ),
          ],
        ),
        SubscriptionProvider(
          name: 'Disney',
          subscriptions: [
            SubscriptionTemplate(
              name: 'Disney+',
              price: 10.99,
              category: TransactionCategory.entertainment,
            ),
            SubscriptionTemplate(
              name: 'Disney+ Bundle',
              price: 13.99,
              category: TransactionCategory.entertainment,
              note: 'With Hulu & ESPN+',
            ),
          ],
        ),
        SubscriptionProvider(
          name: 'HBO Max',
          subscriptions: [
            SubscriptionTemplate(
              name: 'HBO Max (Max)',
              price: 15.99,
              category: TransactionCategory.entertainment,
            ),
            SubscriptionTemplate(
              name: 'HBO Max (Max) with Ads',
              price: 9.99,
              category: TransactionCategory.entertainment,
            ),
          ],
        ),
        SubscriptionProvider(
          name: 'Hulu',
          subscriptions: [
            SubscriptionTemplate(
              name: 'Hulu',
              price: 7.99,
              category: TransactionCategory.entertainment,
            ),
            SubscriptionTemplate(
              name: 'Hulu (No Ads)',
              price: 14.99,
              category: TransactionCategory.entertainment,
            ),
          ],
        ),
        SubscriptionProvider(
          name: 'Amazon',
          subscriptions: [
            SubscriptionTemplate(
              name: 'Amazon Prime Video',
              price: 8.99,
              category: TransactionCategory.entertainment,
            ),
            SubscriptionTemplate(
              name: 'Amazon Prime',
              price: 14.99,
              category: TransactionCategory.entertainment,
            ),
          ],
        ),
        SubscriptionProvider(
          name: 'Apple TV+',
          subscriptions: [
            SubscriptionTemplate(
              name: 'Apple TV+',
              price: 9.99,
              category: TransactionCategory.entertainment,
            ),
          ],
        ),
        SubscriptionProvider(
          name: 'Paramount+',
          subscriptions: [
            SubscriptionTemplate(
              name: 'Paramount+',
              price: 5.99,
              category: TransactionCategory.entertainment,
            ),
            SubscriptionTemplate(
              name: 'Paramount+ Premium',
              price: 11.99,
              category: TransactionCategory.entertainment,
            ),
          ],
        ),
        SubscriptionProvider(
          name: 'Peacock',
          subscriptions: [
            SubscriptionTemplate(
              name: 'Peacock',
              price: 5.99,
              category: TransactionCategory.entertainment,
            ),
            SubscriptionTemplate(
              name: 'Peacock Premium Plus',
              price: 11.99,
              category: TransactionCategory.entertainment,
            ),
          ],
        ),
        SubscriptionProvider(
          name: 'Spotify',
          subscriptions: [
            SubscriptionTemplate(
              name: 'Spotify',
              price: 10.99,
              category: TransactionCategory.entertainment,
            ),
            SubscriptionTemplate(
              name: 'Spotify Family',
              price: 16.99,
              category: TransactionCategory.entertainment,
            ),
          ],
        ),
        SubscriptionProvider(
          name: 'Apple Music',
          subscriptions: [
            SubscriptionTemplate(
              name: 'Apple Music',
              price: 10.99,
              category: TransactionCategory.entertainment,
            ),
            SubscriptionTemplate(
              name: 'Apple Music Family',
              price: 16.99,
              category: TransactionCategory.entertainment,
            ),
          ],
        ),
        SubscriptionProvider(
          name: 'YouTube Premium',
          subscriptions: [
            SubscriptionTemplate(
              name: 'YouTube Premium',
              price: 13.99,
              category: TransactionCategory.entertainment,
            ),
          ],
        ),
      ],
    ),
    SubscriptionCategory(
      name: 'Software & Cloud',
      icon: '💻',
      providers: [
        SubscriptionProvider(
          name: 'Microsoft 365',
          subscriptions: [
            SubscriptionTemplate(
              name: 'Microsoft 365 Personal',
              price: 6.99,
              category: TransactionCategory.other,
            ),
            SubscriptionTemplate(
              name: 'Microsoft 365 Family',
              price: 9.99,
              category: TransactionCategory.other,
            ),
          ],
        ),
        SubscriptionProvider(
          name: 'Adobe',
          subscriptions: [
            SubscriptionTemplate(
              name: 'Adobe Creative Cloud',
              price: 54.99,
              category: TransactionCategory.other,
            ),
            SubscriptionTemplate(
              name: 'Adobe Lightroom',
              price: 9.99,
              category: TransactionCategory.other,
            ),
          ],
        ),
        SubscriptionProvider(
          name: 'Dropbox',
          subscriptions: [
            SubscriptionTemplate(
              name: 'Dropbox Plus',
              price: 9.99,
              category: TransactionCategory.other,
            ),
            SubscriptionTemplate(
              name: 'Dropbox Professional',
              price: 16.99,
              category: TransactionCategory.other,
            ),
          ],
        ),
        SubscriptionProvider(
          name: 'iCloud+',
          subscriptions: [
            SubscriptionTemplate(
              name: 'iCloud+ 50GB',
              price: 0.99,
              category: TransactionCategory.other,
            ),
            SubscriptionTemplate(
              name: 'iCloud+ 200GB',
              price: 2.99,
              category: TransactionCategory.other,
            ),
            SubscriptionTemplate(
              name: 'iCloud+ 2TB',
              price: 9.99,
              category: TransactionCategory.other,
            ),
          ],
        ),
        SubscriptionProvider(
          name: 'Google One',
          subscriptions: [
            SubscriptionTemplate(
              name: 'Google One 100GB',
              price: 1.99,
              category: TransactionCategory.other,
            ),
            SubscriptionTemplate(
              name: 'Google One 200GB',
              price: 2.99,
              category: TransactionCategory.other,
            ),
            SubscriptionTemplate(
              name: 'Google One 2TB',
              price: 9.99,
              category: TransactionCategory.other,
            ),
          ],
        ),
        SubscriptionProvider(
          name: 'GitHub Copilot',
          subscriptions: [
            SubscriptionTemplate(
              name: 'GitHub Copilot',
              price: 10.0,
              category: TransactionCategory.other,
            ),
          ],
        ),
      ],
    ),
    SubscriptionCategory(
      name: 'Fitness & Health',
      icon: '💪',
      providers: [
        SubscriptionProvider(
          name: 'Peloton',
          subscriptions: [
            SubscriptionTemplate(
              name: 'Peloton App',
              price: 12.99,
              category: TransactionCategory.healthcare,
            ),
            SubscriptionTemplate(
              name: 'Peloton All-Access',
              price: 44.0,
              category: TransactionCategory.healthcare,
            ),
          ],
        ),
        SubscriptionProvider(
          name: 'Apple Fitness+',
          subscriptions: [
            SubscriptionTemplate(
              name: 'Apple Fitness+',
              price: 9.99,
              category: TransactionCategory.healthcare,
            ),
          ],
        ),
        SubscriptionProvider(
          name: 'Strava',
          subscriptions: [
            SubscriptionTemplate(
              name: 'Strava Premium',
              price: 11.99,
              category: TransactionCategory.healthcare,
            ),
          ],
        ),
        SubscriptionProvider(
          name: 'MyFitnessPal',
          subscriptions: [
            SubscriptionTemplate(
              name: 'MyFitnessPal Premium',
              price: 9.99,
              category: TransactionCategory.healthcare,
            ),
          ],
        ),
      ],
    ),
    SubscriptionCategory(
      name: 'Food & Delivery',
      icon: '🍔',
      providers: [
        SubscriptionProvider(
          name: 'Instacart+',
          subscriptions: [
            SubscriptionTemplate(
              name: 'Instacart+',
              price: 9.99,
              category: TransactionCategory.food,
            ),
          ],
        ),
        SubscriptionProvider(
          name: 'DoorDash',
          subscriptions: [
            SubscriptionTemplate(
              name: 'DoorDash DashPass',
              price: 9.99,
              category: TransactionCategory.food,
            ),
          ],
        ),
        SubscriptionProvider(
          name: 'Uber Eats',
          subscriptions: [
            SubscriptionTemplate(
              name: 'Uber Eats Pass',
              price: 9.99,
              category: TransactionCategory.food,
            ),
          ],
        ),
        SubscriptionProvider(
          name: 'HelloFresh',
          subscriptions: [
            SubscriptionTemplate(
              name: 'HelloFresh',
              price: 7.99,
              category: TransactionCategory.food,
              note: 'Price per serving, varies by plan',
            ),
          ],
        ),
        SubscriptionProvider(
          name: 'Blue Apron',
          subscriptions: [
            SubscriptionTemplate(
              name: 'Blue Apron',
              price: 7.49,
              category: TransactionCategory.food,
              note: 'Price per serving, varies by plan',
            ),
          ],
        ),
      ],
    ),
    SubscriptionCategory(
      name: 'Productivity & Learning',
      icon: '📚',
      providers: [
        SubscriptionProvider(
          name: 'Notion',
          subscriptions: [
            SubscriptionTemplate(
              name: 'Notion Plus',
              price: 8.0,
              category: TransactionCategory.other,
            ),
            SubscriptionTemplate(
              name: 'Notion Business',
              price: 15.0,
              category: TransactionCategory.other,
            ),
          ],
        ),
        SubscriptionProvider(
          name: 'Evernote',
          subscriptions: [
            SubscriptionTemplate(
              name: 'Evernote Personal',
              price: 7.99,
              category: TransactionCategory.other,
            ),
            SubscriptionTemplate(
              name: 'Evernote Professional',
              price: 14.99,
              category: TransactionCategory.other,
            ),
          ],
        ),
        SubscriptionProvider(
          name: 'Grammarly',
          subscriptions: [
            SubscriptionTemplate(
              name: 'Grammarly Premium',
              price: 12.0,
              category: TransactionCategory.other,
            ),
            SubscriptionTemplate(
              name: 'Grammarly Business',
              price: 15.0,
              category: TransactionCategory.other,
            ),
          ],
        ),
        SubscriptionProvider(
          name: 'LinkedIn',
          subscriptions: [
            SubscriptionTemplate(
              name: 'LinkedIn Premium Career',
              price: 29.99,
              category: TransactionCategory.other,
            ),
            SubscriptionTemplate(
              name: 'LinkedIn Premium Business',
              price: 59.99,
              category: TransactionCategory.other,
            ),
          ],
        ),
        SubscriptionProvider(
          name: 'Coursera',
          subscriptions: [
            SubscriptionTemplate(
              name: 'Coursera Plus',
              price: 59.0,
              category: TransactionCategory.education,
            ),
          ],
        ),
        SubscriptionProvider(
          name: 'MasterClass',
          subscriptions: [
            SubscriptionTemplate(
              name: 'MasterClass',
              price: 10.0,
              category: TransactionCategory.education,
            ),
          ],
        ),
      ],
    ),
    SubscriptionCategory(
      name: 'Gaming',
      icon: '🎮',
      providers: [
        SubscriptionProvider(
          name: 'Xbox Game Pass',
          subscriptions: [
            SubscriptionTemplate(
              name: 'Xbox Game Pass Console',
              price: 9.99,
              category: TransactionCategory.entertainment,
            ),
            SubscriptionTemplate(
              name: 'Xbox Game Pass Ultimate',
              price: 16.99,
              category: TransactionCategory.entertainment,
            ),
          ],
        ),
        SubscriptionProvider(
          name: 'PlayStation Plus',
          subscriptions: [
            SubscriptionTemplate(
              name: 'PlayStation Plus Essential',
              price: 9.99,
              category: TransactionCategory.entertainment,
            ),
            SubscriptionTemplate(
              name: 'PlayStation Plus Extra',
              price: 14.99,
              category: TransactionCategory.entertainment,
            ),
            SubscriptionTemplate(
              name: 'PlayStation Plus Premium',
              price: 17.99,
              category: TransactionCategory.entertainment,
            ),
          ],
        ),
        SubscriptionProvider(
          name: 'Nintendo Switch Online',
          subscriptions: [
            SubscriptionTemplate(
              name: 'Nintendo Switch Online',
              price: 3.99,
              category: TransactionCategory.entertainment,
            ),
            SubscriptionTemplate(
              name: 'Nintendo Switch Online Annual',
              price: 19.99,
              category: TransactionCategory.entertainment,
              note: 'Annual subscription',
            ),
          ],
        ),
      ],
    ),
    SubscriptionCategory(
      name: 'News & Publications',
      icon: '📰',
      providers: [
        SubscriptionProvider(
          name: 'New York Times',
          subscriptions: [
            SubscriptionTemplate(
              name: 'New York Times',
              price: 25.0,
              category: TransactionCategory.other,
            ),
          ],
        ),
        SubscriptionProvider(
          name: 'Wall Street Journal',
          subscriptions: [
            SubscriptionTemplate(
              name: 'Wall Street Journal',
              price: 38.99,
              category: TransactionCategory.other,
            ),
          ],
        ),
        SubscriptionProvider(
          name: 'Washington Post',
          subscriptions: [
            SubscriptionTemplate(
              name: 'Washington Post Digital',
              price: 4.0,
              category: TransactionCategory.other,
            ),
          ],
        ),
        SubscriptionProvider(
          name: 'Medium',
          subscriptions: [
            SubscriptionTemplate(
              name: 'Medium',
              price: 5.0,
              category: TransactionCategory.other,
            ),
          ],
        ),
      ],
    ),
    SubscriptionCategory(
      name: 'Other Services',
      icon: '🔔',
      providers: [
        SubscriptionProvider(
          name: 'Audible',
          subscriptions: [
            SubscriptionTemplate(
              name: 'Audible',
              price: 14.95,
              category: TransactionCategory.entertainment,
            ),
          ],
        ),
        SubscriptionProvider(
          name: 'Kindle Unlimited',
          subscriptions: [
            SubscriptionTemplate(
              name: 'Kindle Unlimited',
              price: 9.99,
              category: TransactionCategory.entertainment,
            ),
          ],
        ),
        SubscriptionProvider(
          name: 'VPN Service',
          subscriptions: [
            SubscriptionTemplate(
              name: 'VPN Service',
              price: 5.99,
              category: TransactionCategory.other,
              note: 'Average price, varies by provider',
            ),
          ],
        ),
        SubscriptionProvider(
          name: 'Password Manager',
          subscriptions: [
            SubscriptionTemplate(
              name: 'Password Manager',
              price: 3.99,
              category: TransactionCategory.other,
              note: 'Average price, varies by provider',
            ),
          ],
        ),
      ],
    ),
  ];
}

