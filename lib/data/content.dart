import 'package:flutter/material.dart';

import '../models/question.dart';
import '../models/section.dart';

/// Static syllabus content.
///
/// The first [freeSectionCount] sections are always playable; the rest are
/// gated behind the full-access unlock.
abstract final class Content {
  static const int freeSectionCount = 3;

  static const List<Section> sections = [
    Section(
      id: 'pct',
      title: 'Percentages',
      blurb: 'Base values, change, successive effects',
      icon: Icons.percent,
      accent: Color(0xFF4F7CFF),
    ),
    Section(
      id: 'ratio',
      title: 'Ratio & Proportion',
      blurb: 'Sharing, scaling, partnerships',
      icon: Icons.balance,
      accent: Color(0xFF00A88F),
    ),
    Section(
      id: 'avg',
      title: 'Averages',
      blurb: 'Means, weighted means, replacements',
      icon: Icons.timeline,
      accent: Color(0xFFE0952B),
    ),
    Section(
      id: 'tsd',
      title: 'Time, Speed & Distance',
      blurb: 'Trains, boats, relative motion',
      icon: Icons.speed,
      accent: Color(0xFFD2544F),
    ),
    Section(
      id: 'pnl',
      title: 'Profit & Loss',
      blurb: 'Cost price, discounts, margins',
      icon: Icons.sell,
      accent: Color(0xFF8B5CF6),
    ),
    Section(
      id: 'nums',
      title: 'Number System',
      blurb: 'Factors, primes, divisibility',
      icon: Icons.tag,
      accent: Color(0xFF0EA5E9),
    ),
    Section(
      id: 'sici',
      title: 'Interest',
      blurb: 'Simple and compound growth',
      icon: Icons.savings,
      accent: Color(0xFF16A34A),
    ),
  ];

  static Section sectionById(String id) =>
      sections.firstWhere((section) => section.id == id);

  static List<Question> questionsFor(String sectionId) =>
      questions.where((question) => question.sectionId == sectionId).toList();

  /// Every topic label that appears in the bank, in syllabus order.
  static List<String> get allTopics {
    final seen = <String>{};
    for (final question in questions) {
      seen.add(question.topic);
    }
    return seen.toList();
  }

  static const List<Question> questions = [
    // ---------------------------------------------------------------- pct
    Question(
      id: 'pct-1',
      sectionId: 'pct',
      topic: 'Percentage basics',
      prompt: 'What is 15% of 240?',
      options: ['32', '36', '40', '42'],
      correctIndex: 1,
      explanation: '240 x 15/100 = 36.',
    ),
    Question(
      id: 'pct-2',
      sectionId: 'pct',
      topic: 'Percentage change',
      prompt: 'A value rises from 80 to 100. What is the percentage increase?',
      options: ['20%', '25%', '28%', '30%'],
      correctIndex: 1,
      explanation: 'Increase 20 on a base of 80 gives 20/80 = 25%.',
    ),
    Question(
      id: 'pct-3',
      sectionId: 'pct',
      topic: 'Successive change',
      prompt: 'A price rises 20% and then falls 20%. What is the net change?',
      options: ['No change', '4% decrease', '4% increase', '2% decrease'],
      correctIndex: 1,
      explanation: '1.20 x 0.80 = 0.96, so the value drops by 4%.',
    ),
    Question(
      id: 'pct-4',
      sectionId: 'pct',
      topic: 'Percentage basics',
      prompt: '45 is what percent of 180?',
      options: ['20%', '22.5%', '25%', '30%'],
      correctIndex: 2,
      explanation: '45/180 = 0.25 = 25%.',
    ),
    Question(
      id: 'pct-5',
      sectionId: 'pct',
      topic: 'Percentage basics',
      prompt: '30% of a number is 72. What is the number?',
      options: ['200', '216', '240', '260'],
      correctIndex: 2,
      explanation: '72 x 100/30 = 240.',
    ),
    Question(
      id: 'pct-6',
      sectionId: 'pct',
      topic: 'Successive change',
      prompt:
          'Two successive discounts of 10% and 20% equal a single discount of:',
      options: ['26%', '28%', '30%', '32%'],
      correctIndex: 1,
      explanation: '1 - (0.90 x 0.80) = 0.28, i.e. 28%.',
    ),

    // -------------------------------------------------------------- ratio
    Question(
      id: 'ratio-1',
      sectionId: 'ratio',
      topic: 'Simple ratio',
      prompt: 'Divide 600 in the ratio 2 : 3. What is the smaller part?',
      options: ['200', '240', '260', '300'],
      correctIndex: 1,
      explanation: '600 x 2/5 = 240.',
    ),
    Question(
      id: 'ratio-2',
      sectionId: 'ratio',
      topic: 'Compound ratio',
      prompt: 'If a : b = 3 : 4 and b : c = 2 : 5, then a : c equals:',
      options: ['3 : 10', '6 : 5', '3 : 5', '2 : 5'],
      correctIndex: 0,
      explanation: 'a : c = (3 x 2) : (4 x 5) = 6 : 20 = 3 : 10.',
    ),
    Question(
      id: 'ratio-3',
      sectionId: 'ratio',
      topic: 'Proportion',
      prompt: 'The mean proportional between 4 and 25 is:',
      options: ['8', '10', '12.5', '14.5'],
      correctIndex: 1,
      explanation: 'Square root of (4 x 25) = square root of 100 = 10.',
    ),
    Question(
      id: 'ratio-4',
      sectionId: 'ratio',
      topic: 'Partnership',
      prompt:
          'A and B invest Rs 5000 and Rs 7000 for the same period. A profit of '
          'Rs 3600 is shared. What is A\'s share?',
      options: ['Rs 1400', 'Rs 1500', 'Rs 1800', 'Rs 2100'],
      correctIndex: 1,
      explanation: '3600 x 5/12 = 1500.',
    ),
    Question(
      id: 'ratio-5',
      sectionId: 'ratio',
      topic: 'Inverse proportion',
      prompt:
          'If 8 workers finish a job in 12 days, how long do 6 workers take?',
      options: ['9 days', '14 days', '16 days', '18 days'],
      correctIndex: 2,
      explanation: 'Work is constant: (8 x 12)/6 = 16 days.',
    ),
    Question(
      id: 'ratio-6',
      sectionId: 'ratio',
      topic: 'Simple ratio',
      prompt:
          'Two numbers are in the ratio 5 : 8. Adding 6 to each makes the ratio '
          '11 : 14. What is the smaller number?',
      options: ['5', '10', '15', '20'],
      correctIndex: 0,
      explanation: 'Solving (5x+6)/(8x+6) = 11/14 gives x = 1, so 5 and 8.',
    ),

    // ---------------------------------------------------------------- avg
    Question(
      id: 'avg-1',
      sectionId: 'avg',
      topic: 'Simple average',
      prompt: 'What is the average of 12, 15, 18 and 21?',
      options: ['15.5', '16.0', '16.5', '17.0'],
      correctIndex: 2,
      explanation: '66/4 = 16.5.',
    ),
    Question(
      id: 'avg-2',
      sectionId: 'avg',
      topic: 'Simple average',
      prompt: 'The average of the first 10 natural numbers is:',
      options: ['5.0', '5.5', '6.0', '6.5'],
      correctIndex: 1,
      explanation: '55/10 = 5.5.',
    ),
    Question(
      id: 'avg-3',
      sectionId: 'avg',
      topic: 'Average change',
      prompt:
          'The average of 5 numbers is 20. If 40 is removed, the average of the '
          'rest is:',
      options: ['12', '15', '16', '18'],
      correctIndex: 1,
      explanation: '(100 - 40)/4 = 15.',
    ),
    Question(
      id: 'avg-4',
      sectionId: 'avg',
      topic: 'Weighted average',
      prompt:
          'A class of 20 averages 60 marks, another of 30 averages 70. What is '
          'the combined average?',
      options: ['64', '65', '66', '68'],
      correctIndex: 2,
      explanation: '(1200 + 2100)/50 = 66.',
    ),
    Question(
      id: 'avg-5',
      sectionId: 'avg',
      topic: 'Average change',
      prompt:
          'The average age of 4 members is 28. A new member drops the average '
          'to 27. How old is the new member?',
      options: ['21', '23', '24', '25'],
      correctIndex: 1,
      explanation: '(27 x 5) - (28 x 4) = 135 - 112 = 23.',
    ),
    Question(
      id: 'avg-6',
      sectionId: 'avg',
      topic: 'Weighted average',
      prompt:
          'The average of 11 results is 50. The first six average 49 and the '
          'last six average 52. What is the sixth result?',
      options: ['52', '54', '56', '58'],
      correctIndex: 2,
      explanation: '(6 x 49) + (6 x 52) - (11 x 50) = 606 - 550 = 56.',
    ),

    // ---------------------------------------------------------------- tsd
    Question(
      id: 'tsd-1',
      sectionId: 'tsd',
      topic: 'Unit conversion',
      prompt: 'Convert 72 km/h into metres per second.',
      options: ['15 m/s', '18 m/s', '20 m/s', '25 m/s'],
      correctIndex: 2,
      explanation: '72 x 5/18 = 20 m/s.',
    ),
    Question(
      id: 'tsd-2',
      sectionId: 'tsd',
      topic: 'Basic motion',
      prompt: 'How long does a 150 km journey take at 50 km/h?',
      options: ['2 hours', '2.5 hours', '3 hours', '3.5 hours'],
      correctIndex: 2,
      explanation: '150/50 = 3 hours.',
    ),
    Question(
      id: 'tsd-3',
      sectionId: 'tsd',
      topic: 'Trains',
      prompt:
          'A 200 m long train runs at 36 km/h. How long does it take to pass a '
          'pole?',
      options: ['10 s', '18 s', '20 s', '24 s'],
      correctIndex: 2,
      explanation: '36 km/h = 10 m/s, so 200/10 = 20 s.',
    ),
    Question(
      id: 'tsd-4',
      sectionId: 'tsd',
      topic: 'Average speed',
      prompt:
          'Half a journey is covered at 40 km/h and half at 60 km/h. The '
          'average speed is:',
      options: ['46 km/h', '48 km/h', '50 km/h', '52 km/h'],
      correctIndex: 1,
      explanation: 'Harmonic mean: (2 x 40 x 60)/100 = 48 km/h.',
    ),
    Question(
      id: 'tsd-5',
      sectionId: 'tsd',
      topic: 'Relative motion',
      prompt:
          'A walks at 5 km/h and B at 7 km/h in opposite directions from the '
          'same point. How far apart are they after 2 hours?',
      options: ['12 km', '14 km', '20 km', '24 km'],
      correctIndex: 3,
      explanation: 'Relative speed 12 km/h x 2 h = 24 km.',
    ),
    Question(
      id: 'tsd-6',
      sectionId: 'tsd',
      topic: 'Boats and streams',
      prompt:
          'A boat does 10 km/h in still water; the stream runs at 2 km/h. How '
          'long does 24 km downstream take?',
      options: ['1.5 hours', '2 hours', '2.5 hours', '3 hours'],
      correctIndex: 1,
      explanation: 'Downstream speed 12 km/h, so 24/12 = 2 hours.',
    ),

    // ---------------------------------------------------------------- pnl
    Question(
      id: 'pnl-1',
      sectionId: 'pnl',
      topic: 'Profit percent',
      prompt: 'An item costing Rs 400 sells for Rs 500. What is the profit?',
      options: ['20%', '22%', '25%', '30%'],
      correctIndex: 2,
      explanation: '100/400 = 25%.',
    ),
    Question(
      id: 'pnl-2',
      sectionId: 'pnl',
      topic: 'Cost price',
      prompt: 'An article sold for Rs 270 at a 10% loss. What did it cost?',
      options: ['Rs 290', 'Rs 297', 'Rs 300', 'Rs 310'],
      correctIndex: 2,
      explanation: '270/0.90 = 300.',
    ),
    Question(
      id: 'pnl-3',
      sectionId: 'pnl',
      topic: 'Selling price',
      prompt: 'Cost price is Rs 250 and the profit is 20%. Find the sale price.',
      options: ['Rs 280', 'Rs 290', 'Rs 300', 'Rs 310'],
      correctIndex: 2,
      explanation: '250 x 1.20 = 300.',
    ),
    Question(
      id: 'pnl-4',
      sectionId: 'pnl',
      topic: 'Discount',
      prompt: 'A Rs 500 marked item carries a 10% discount. The sale price is:',
      options: ['Rs 440', 'Rs 450', 'Rs 460', 'Rs 475'],
      correctIndex: 1,
      explanation: '500 x 0.90 = 450.',
    ),
    Question(
      id: 'pnl-5',
      sectionId: 'pnl',
      topic: 'Cost price',
      prompt: 'Selling at Rs 600 gives a 20% gain. What is the cost price?',
      options: ['Rs 480', 'Rs 500', 'Rs 520', 'Rs 540'],
      correctIndex: 1,
      explanation: '600/1.20 = 500.',
    ),
    Question(
      id: 'pnl-6',
      sectionId: 'pnl',
      topic: 'Profit percent',
      prompt:
          'Two articles sell for Rs 990 each, one at 10% gain and one at 10% '
          'loss. The net result is:',
      options: ['No profit or loss', '1% loss', '1% gain', '2% loss'],
      correctIndex: 1,
      explanation: 'Cost 900 + 1100 = 2000 against 1980 received: 1% loss.',
    ),

    // --------------------------------------------------------------- nums
    Question(
      id: 'nums-1',
      sectionId: 'nums',
      topic: 'LCM and HCF',
      prompt: 'What is the LCM of 12 and 18?',
      options: ['24', '36', '54', '72'],
      correctIndex: 1,
      explanation: '12 = 2^2 x 3, 18 = 2 x 3^2, so LCM = 2^2 x 3^2 = 36.',
    ),
    Question(
      id: 'nums-2',
      sectionId: 'nums',
      topic: 'LCM and HCF',
      prompt: 'What is the HCF of 24 and 36?',
      options: ['6', '8', '12', '18'],
      correctIndex: 2,
      explanation: 'Common factors give 2^2 x 3 = 12.',
    ),
    Question(
      id: 'nums-3',
      sectionId: 'nums',
      topic: 'Primes',
      prompt: 'Which of these is a prime number?',
      options: ['87', '89', '91', '93'],
      correctIndex: 1,
      explanation: '87 = 3 x 29, 91 = 7 x 13, 93 = 3 x 31; 89 has no factors.',
    ),
    Question(
      id: 'nums-4',
      sectionId: 'nums',
      topic: 'Remainders',
      prompt: 'What is the remainder when 17 squared is divided by 5?',
      options: ['1', '2', '3', '4'],
      correctIndex: 3,
      explanation: '289 = 57 x 5 + 4.',
    ),
    Question(
      id: 'nums-5',
      sectionId: 'nums',
      topic: 'Unit digits',
      prompt: 'What is the unit digit of 7 raised to the power 4?',
      options: ['1', '3', '7', '9'],
      correctIndex: 0,
      explanation: '7^4 = 2401, so the unit digit is 1.',
    ),
    Question(
      id: 'nums-6',
      sectionId: 'nums',
      topic: 'Series',
      prompt: 'What is the sum of the first 20 natural numbers?',
      options: ['180', '190', '200', '210'],
      correctIndex: 3,
      explanation: '20 x 21/2 = 210.',
    ),

    // --------------------------------------------------------------- sici
    Question(
      id: 'sici-1',
      sectionId: 'sici',
      topic: 'Simple interest',
      prompt: 'Find the simple interest on Rs 5000 at 8% for 2 years.',
      options: ['Rs 640', 'Rs 720', 'Rs 800', 'Rs 880'],
      correctIndex: 2,
      explanation: '5000 x 8 x 2/100 = 800.',
    ),
    Question(
      id: 'sici-2',
      sectionId: 'sici',
      topic: 'Compound interest',
      prompt: 'Find the compound interest on Rs 10000 at 10% for 2 years.',
      options: ['Rs 2000', 'Rs 2100', 'Rs 2200', 'Rs 2310'],
      correctIndex: 1,
      explanation: '10000 x 1.1^2 = 12100, so the interest is 2100.',
    ),
    Question(
      id: 'sici-3',
      sectionId: 'sici',
      topic: 'Simple interest',
      prompt: 'What amount does Rs 12000 grow to at 5% simple interest in 3 years?',
      options: ['Rs 13500', 'Rs 13800', 'Rs 14000', 'Rs 14400'],
      correctIndex: 1,
      explanation: 'Interest 1800 added to the principal gives 13800.',
    ),
    Question(
      id: 'sici-4',
      sectionId: 'sici',
      topic: 'Rate and time',
      prompt: 'A sum doubles in 8 years under simple interest. The rate is:',
      options: ['10%', '12%', '12.5%', '15%'],
      correctIndex: 2,
      explanation: 'Interest equals the principal, so rate = 100/8 = 12.5%.',
    ),
    Question(
      id: 'sici-5',
      sectionId: 'sici',
      topic: 'Compound interest',
      prompt:
          'Find the difference between compound and simple interest on Rs 8000 '
          'at 10% for 2 years.',
      options: ['Rs 60', 'Rs 80', 'Rs 100', 'Rs 120'],
      correctIndex: 1,
      explanation: 'The gap is P x r^2 = 8000 x 0.01 = 80.',
    ),
    Question(
      id: 'sici-6',
      sectionId: 'sici',
      topic: 'Rate and time',
      prompt:
          'Simple interest of Rs 720 accrues over 4 years at 6%. What is the '
          'principal?',
      options: ['Rs 2500', 'Rs 2800', 'Rs 3000', 'Rs 3200'],
      correctIndex: 2,
      explanation: '720 x 100/(4 x 6) = 3000.',
    ),
  ];
}
