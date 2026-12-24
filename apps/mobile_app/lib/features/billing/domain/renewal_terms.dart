import '../../../l10n/l10n.dart';
import 'billing_models.dart';

/// The first renewal of a plan bought on [from]: one month or one year later,
/// on the same day, or on the last day of a shorter month (31 January → 28
/// February), which is how the stores count.
DateTime firstRenewalDate(DateTime from, BillingCycle cycle) {
  final months = cycle == BillingCycle.yearly ? 12 : 1;
  final lastDay = DateTime(from.year, from.month + months + 1, 0);
  final day = from.day < lastDay.day ? from.day : lastDay.day;
  return DateTime(lastDay.year, lastDay.month, day);
}

/// A price as the store gives it: the number and its currency, never the text.
typedef StorePrice = ({double amount, String currency});

/// How much a year paid at once costs less than twelve months, as a whole
/// percentage rounded down (never more than it is). Null, and then nothing is
/// written, when a price is missing, the currencies differ or there is no saving.
int? yearlySavingPercent(StorePrice? monthly, StorePrice? yearly) {
  if (monthly == null || yearly == null || monthly.currency != yearly.currency) return null;
  // In thousandths, whole numbers: 0.1 + 0.2 must not cost a point.
  final twelve = (monthly.amount * 1000).round() * 12;
  final year = (yearly.amount * 1000).round();
  if (twelve <= 0 || year <= 0 || year >= twelve) return null;
  final percent = (twelve - year) * 100 ~/ twelve;
  return percent > 0 ? percent : null;
}

/// Price, period, date of the renewal and «until you cancel»: the sentence the
/// owner reads right above the button that pays. [price] is the store's own
/// text (currency and taxes of the owner's country), [date] already formatted.
String renewalSentence(
  AppLocalizations l10n, {
  required BillingCycle cycle,
  required String price,
  required String date,
}) =>
    cycle == BillingCycle.yearly
        ? l10n.renewYearly(price, date)
        : l10n.renewMonthly(price, date);
