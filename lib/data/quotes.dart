import '../models/models.dart';

class QuoteLibrary {
  static const motivation = <Quote>[
    Quote(text: 'Begin before the mood arrives.', author: 'Lustre', collection: 'motivation'),
    Quote(text: 'Quiet work still counts.', author: 'Lustre', collection: 'motivation'),
    Quote(text: 'One honest hour can turn a day.', author: 'Lustre', collection: 'motivation'),
    Quote(text: 'Make it smaller, then start.', author: 'Lustre', collection: 'motivation'),
    Quote(text: 'Direction beats intensity.', author: 'Lustre', collection: 'motivation'),
    Quote(text: 'Finish the next true thing.', author: 'Lustre', collection: 'motivation'),
    Quote(text: 'Leave the desk kinder than you found it.', author: 'Lustre', collection: 'motivation'),
    Quote(text: 'Practice is a form of hope.', author: 'Lustre', collection: 'motivation'),
    Quote(text: 'The draft is allowed to be ugly.', author: 'Lustre', collection: 'motivation'),
    Quote(text: 'Protect the first twenty minutes.', author: 'Lustre', collection: 'motivation'),
  ];

  static const positive = <Quote>[
    Quote(text: 'There is room for a gentle pace.', author: 'Lustre', collection: 'positive'),
    Quote(text: 'Soft light still warms a room.', author: 'Lustre', collection: 'positive'),
    Quote(text: 'You can start again at 2 p.m.', author: 'Lustre', collection: 'positive'),
    Quote(text: 'Kindness is a practical skill.', author: 'Lustre', collection: 'positive'),
    Quote(text: 'A clear desk is a small mercy.', author: 'Lustre', collection: 'positive'),
    Quote(text: 'Let today be enough.', author: 'Lustre', collection: 'positive'),
    Quote(text: 'Breathe once, then choose.', author: 'Lustre', collection: 'positive'),
    Quote(text: 'Good enough can be beautiful.', author: 'Lustre', collection: 'positive'),
    Quote(text: 'The window is still there.', author: 'Lustre', collection: 'positive'),
    Quote(text: 'You are allowed to rest on purpose.', author: 'Lustre', collection: 'positive'),
  ];

  static const wisdom = <Quote>[
    Quote(
      text: 'You have power over your mind — not outside events.',
      author: 'Marcus Aurelius',
      collection: 'wisdom',
    ),
    Quote(
      text: 'We suffer more in imagination than in reality.',
      author: 'Seneca',
      collection: 'wisdom',
    ),
    Quote(
      text: 'No man is free who is not master of himself.',
      author: 'Epictetus',
      collection: 'wisdom',
    ),
    Quote(
      text: 'The obstacle is the way.',
      author: 'Marcus Aurelius',
      collection: 'wisdom',
    ),
    Quote(
      text: 'Luck is what happens when preparation meets opportunity.',
      author: 'Seneca',
      collection: 'wisdom',
    ),
    Quote(
      text: 'If it is not right, do not do it. If it is not true, do not say it.',
      author: 'Marcus Aurelius',
      collection: 'wisdom',
    ),
    Quote(text: 'Measure twice. Speak once.', author: 'Lustre', collection: 'wisdom'),
    Quote(text: 'A still pond shows the sky more clearly.', author: 'Lustre', collection: 'wisdom'),
    Quote(text: 'What you repeat, you become.', author: 'Lustre', collection: 'wisdom'),
    Quote(text: 'Leave margin in the day, and in the sentence.', author: 'Lustre', collection: 'wisdom'),
  ];

  static Quote daily(String collection) {
    final list = switch (collection) {
      'motivation' => motivation,
      'positive' => positive,
      _ => wisdom,
    };
    final index = DateTime.now().difference(DateTime(DateTime.now().year)).inDays % list.length;
    return list[index];
  }

  static Quote forWidget(String widgetId) {
    return switch (widgetId) {
      'quote_motivation' => daily('motivation'),
      'quote_positive' => daily('positive'),
      _ => daily('wisdom'),
    };
  }
}
