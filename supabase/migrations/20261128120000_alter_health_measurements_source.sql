-- BT7.H1: ölçümün kaynağı ve Health Connect kaydının tekrar eklenmesini önleyen kısıt.
-- Elle girilen ölçümler 'manual' ve external_id'siz kalır; Health Connect'ten
-- aktarılanlar o kaydın kimliğini taşır. Tekrar kısıtı kullanıcı başınadır:
-- başka bir kullanıcının aynı kimlikli kaydı çakışma üretmez (varlığı sızmaz).
-- Yetki tablo düzeyinde (rls_health_measurements); yeni politika gerekmez.
alter table public.health_measurements
  add column source text not null default 'manual'
    constraint health_measurements_source_check
      check (source in ('manual', 'health_connect')),
  add column external_id text
    constraint health_measurements_external_id_check
      check (char_length(external_id) between 1 and 200),
  add constraint health_measurements_source_external_id_pair
    check ((source = 'manual') = (external_id is null)),
  add constraint health_measurements_external_unique
    unique (user_id, source, external_id);
