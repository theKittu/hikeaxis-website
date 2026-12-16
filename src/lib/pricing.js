export const TRAINING_MODE_LABELS = {
  group_5_10: 'Group Training (5–10 Students)',
  group_2_4: 'Group Training (2–4 Students)',
  one_to_one: 'One-to-One Training',
};

export const TRAINING_MODE_SHORT_LABELS = {
  group_5_10: 'Group (5–10)',
  group_2_4: 'Group (2–4)',
  one_to_one: 'One-to-One',
};

export function formatINR(amount) {
  if (amount === null || amount === undefined || Number.isNaN(Number(amount))) {
    return null;
  }
  return new Intl.NumberFormat('en-IN', {
    style: 'currency',
    currency: 'INR',
    maximumFractionDigits: 0,
  }).format(Number(amount));
}

export function calculateEffectivePrice(pricingRecord, referenceDate = new Date()) {
  if (!pricingRecord) return null;

  const originalPrice = Number(pricingRecord.original_price);
  const discountedPrice =
    pricingRecord.discounted_price !== null && pricingRecord.discounted_price !== undefined
      ? Number(pricingRecord.discounted_price)
      : null;

  if (Number.isNaN(originalPrice) || originalPrice < 0) {
    return null;
  }

  const now = referenceDate.getTime();
  const startMs = pricingRecord.offer_start_date
    ? new Date(pricingRecord.offer_start_date).getTime()
    : null;
  const endMs = pricingRecord.offer_end_date
    ? new Date(pricingRecord.offer_end_date).getTime()
    : null;

  const withinWindow =
    (startMs === null || now >= startMs) && (endMs === null || now <= endMs);

  const hasValidDiscount =
    Boolean(pricingRecord.is_discount_enabled) &&
    discountedPrice !== null &&
    !Number.isNaN(discountedPrice) &&
    discountedPrice >= 0 &&
    discountedPrice < originalPrice &&
    withinWindow;

  if (!hasValidDiscount) {
    return {
      id: pricingRecord.id,
      trainingMode: pricingRecord.training_mode,
      trainingModeLabel: TRAINING_MODE_LABELS[pricingRecord.training_mode] || pricingRecord.training_mode,
      originalPrice,
      effectivePrice: originalPrice,
      discountedPrice: null,
      discountAmount: 0,
      discountPercentage: 0,
      isDiscountActive: false,
      offerEndDate: null,
      offerStatus: 'Regular Price',
      installmentAvailable: Boolean(pricingRecord.installment_available),
    };
  }

  const discountAmount = originalPrice - discountedPrice;
  const discountPercentage =
    originalPrice > 0 ? Math.round((discountAmount / originalPrice) * 100) : 0;

  return {
    id: pricingRecord.id,
    trainingMode: pricingRecord.training_mode,
    trainingModeLabel: TRAINING_MODE_LABELS[pricingRecord.training_mode] || pricingRecord.training_mode,
    originalPrice,
    effectivePrice: discountedPrice,
    discountedPrice,
    discountAmount,
    discountPercentage,
    isDiscountActive: true,
    offerEndDate: pricingRecord.offer_end_date || null,
    offerStatus: `${discountPercentage}% OFF`,
    installmentAvailable: Boolean(pricingRecord.installment_available),
  };
}

export function getStartingCoursePrice(pricingList = []) {
  if (!Array.isArray(pricingList) || pricingList.length === 0) return null;

  const computed = pricingList
    .filter((item) => item.is_active && item.show_price)
    .map((item) => calculateEffectivePrice(item))
    .filter(Boolean);

  if (computed.length === 0) return null;

  return computed.reduce((lowest, current) =>
    current.effectivePrice < lowest.effectivePrice ? current : lowest
  );
}

export function formatOfferDate(dateString) {
  if (!dateString) return null;
  const date = new Date(dateString);
  if (Number.isNaN(date.getTime())) return null;
  return new Intl.DateTimeFormat('en-IN', {
    day: 'numeric',
    month: 'short',
    year: 'numeric',
  }).format(date);
}