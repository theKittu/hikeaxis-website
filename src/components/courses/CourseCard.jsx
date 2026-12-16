import { ArrowRight, Clock, Layers } from 'lucide-react';
import { TRAINING_MODE_SHORT_LABELS, formatINR, getStartingCoursePrice } from '../../lib/pricing';
import Badge from '../common/Badge';
import Button from '../common/Button';
import CourseArtwork from './CourseArtwork';
import { TechBadge } from '../common/TechIcon';

export default function CourseCard({ course }) {
  const pricingList = Array.isArray(course?.pricing) ? course.pricing : [];
  const startingPrice = getStartingCoursePrice(pricingList);
  const activePricingCount = pricingList.filter((p) => p.is_active && p.show_price).length;
  const activeModes = pricingList
    .filter((p) => p.is_active)
    .map((p) => TRAINING_MODE_SHORT_LABELS[p.training_mode] || p.training_mode);

  const tools = Array.isArray(course?.tools_technologies) ? course.tools_technologies : [];
  const tierLabel = (activePricingCount || 3) + (activePricingCount === 1 ? ' Tier' : ' Tiers');
  const enrollMode = startingPrice?.trainingMode || 'group_5_10';

  return (
    <article className="group flex h-full flex-col justify-between overflow-hidden rounded-2xl border border-slate-200/90 bg-white shadow-card transition-all duration-300 hover:-translate-y-1.5 hover:border-amber-400/80 hover:shadow-xl">
      <div>
        <div className="relative overflow-hidden">
          {course?.image_url ? (
            <div className="h-44 w-full overflow-hidden bg-slate-900">
              <img
                src={course.image_url}
                alt={course?.title || 'HikeAxis Course'}
                className="h-full w-full object-cover transition-transform duration-500 group-hover:scale-105"
                loading="lazy"
              />
            </div>
          ) : (
            <CourseArtwork course={course} />
          )}

          {startingPrice?.isDiscountActive && (
            <div className="absolute right-3 top-3 z-20">
              <Badge variant="green" className="shadow-sm">
                {startingPrice.discountPercentage}% OFF
              </Badge>
            </div>
          )}
        </div>

        <div className="p-5">
          <div className="flex flex-wrap items-center gap-2">
            {course?.level && (
              <span className="rounded-md bg-amber-50 px-2 py-0.5 text-[11px] font-bold text-amber-800 border border-amber-200/80">
                {course.level}
              </span>
            )}
            {course?.duration_label && (
              <span className="inline-flex items-center gap-1 text-xs font-medium text-brand-muted">
                <Clock className="h-3.5 w-3.5 text-amber-600" />
                {course.duration_label}
              </span>
            )}
          </div>

          <h3 className="mt-3 text-lg font-bold text-brand-navy transition-colors group-hover:text-brand-primary line-clamp-2">
            {course?.title}
          </h3>
          <p className="mt-2 text-sm leading-relaxed text-brand-muted line-clamp-2">
            {course?.short_description}
          </p>

          {tools.length > 0 && (
            <div className="mt-3.5 flex flex-wrap gap-1.5">
              {tools.slice(0, 4).map((tool) => (
                <TechBadge key={tool} name={tool} />
              ))}
            </div>
          )}

          <div className="mt-4 border-t border-slate-100 pt-3 text-xs text-brand-muted">
            <div className="flex items-center gap-2">
              <Layers className="h-3.5 w-3.5 shrink-0 text-brand-secondary" />
              <span className="truncate">
                {activeModes.length > 0
                  ? activeModes.join(' | ')
                  : 'Group (5–10) | Group (2–4) | One-to-One'}
              </span>
            </div>
          </div>
        </div>
      </div>

      <div className="border-t border-slate-100 bg-[#FFFDF9] px-5 pb-5 pt-4">
        {startingPrice ? (
          <div className="mb-4 flex items-center justify-between rounded-xl border border-amber-200/70 bg-white px-3.5 py-2.5">
            <div>
              <span className="block text-[11px] font-medium text-brand-muted">
                Starting from ({TRAINING_MODE_SHORT_LABELS[startingPrice.trainingMode] || startingPrice.trainingMode})
              </span>
              <div className="mt-0.5 flex items-baseline gap-2">
                <span className="text-lg font-extrabold text-brand-primary">
                  {formatINR(startingPrice.effectivePrice)}
                </span>
                {startingPrice.isDiscountActive && (
                  <span className="text-xs text-brand-muted line-through">
                    {formatINR(startingPrice.originalPrice)}
                  </span>
                )}
              </div>
            </div>
            <span className="rounded-md bg-amber-100 px-2 py-1 text-[10px] font-extrabold uppercase text-amber-900">
              {tierLabel}
            </span>
          </div>
        ) : (
          <div className="mb-4 rounded-lg bg-white px-3.5 py-2.5 text-xs text-brand-muted">
            Contact team or book a demo for batch fee details
          </div>
        )}

        <div className="grid grid-cols-2 gap-2.5">
          <Button variant="outline" size="sm" to={'/courses/' + (course?.slug || '')} className="w-full bg-white">
            View Details
          </Button>
          <Button
            variant="primary"
            size="sm"
            to={'/enroll?course=' + (course?.slug || '') + '&mode=' + enrollMode}
            className="w-full"
          >
            Enroll Now
            <ArrowRight className="h-3.5 w-3.5 transition-transform group-hover:translate-x-0.5" />
          </Button>
        </div>
      </div>
    </article>
  );
}
