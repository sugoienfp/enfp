import data from "./countrySurvey.json";

export const COUNTRY_SLUG = data.slug;
export const COUNTRY_TITLE = data.title;
export const FREE_TEXT_NOTICE = data.notice;
export const SELF_UNDERSTANDING = data.selfUnderstanding;
export const COUNTRY_REGIONS = data.regions;
export const ENVIRONMENT_OPTIONS = data.environment;
export const REASON_OPTIONS = data.reasons;

export interface CountryOption {
  label: string;
  okey: string;
  region: string;
}
export const ALL_COUNTRIES: CountryOption[] = data.regions.flatMap((r) =>
  r.countries.map((c) => ({ ...c, region: r.label }))
);
export const countryLabel = (okey: string): string =>
  okey === "other"
    ? "その他（自由記述）"
    : ALL_COUNTRIES.find((c) => c.okey === okey)?.label ?? okey;
