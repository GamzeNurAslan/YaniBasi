begin;
select plan(1);

-- R14: public şemasındaki her tabloda RLS açık.
select tests.rls_enabled('public');

select * from finish();
rollback;
