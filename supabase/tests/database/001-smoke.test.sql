begin;
select plan(3);

select has_extension('pgtap');
select has_schema('tests');
select has_function('tests', 'authenticate_as', array['text']);

select * from finish();
rollback;
