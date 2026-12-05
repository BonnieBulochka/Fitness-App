-- Apple Health / Health Connect gets its own consent line, so it can be
-- withdrawn in Settings → Privacy separately from the health data consent.
alter table public.consent_events drop constraint consent_events_purpose_check;
alter table public.consent_events add constraint consent_events_purpose_check
  check (purpose in ('terms', 'privacy', 'healthData', 'photos', 'healthConnection', 'aiProcessing', 'marketing'));
