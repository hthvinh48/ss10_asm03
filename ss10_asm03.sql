create table employees (
	id serial primary key,
	name varchar(50) not null,
	position varchar(50) not null,
	salary numeric(10,2) check (salary >= 0)
);

create table employee_logs (
	employee_id int not null,
	operation varchar(10) not null check (operation in ('INSERT', 'UPDATE', 'DELETE')),
	old_data jsonb,
	new_data jsonb,
	change_time timestamp not null default current_timestamp
);

create or replace function add_employee_logs()
returns trigger
as $$
begin
	if tg_op = 'INSERT' then
		insert into employee_logs (employee_id, operation, old_data, new_data)
		values (new.id, 'INSERT', null, to_jsonb(new));

	elsif tg_op = 'UPDATE' then
		insert into employee_logs (employee_id, operation, old_data, new_data)
		values (new.id, 'UPDATE', to_jsonb(old), to_jsonb(new));

	elsif tg_op = 'DELETE' then
		insert into employee_logs (employee_id, operation, old_data, new_data)
		values (old.id, 'DELETE', to_jsonb(old), null);

	end if;
	
	return null;
end;
$$ language plpgsql;

create or replace trigger trg_add_employee_logs
after insert or update or delete
on employees
for each row
execute function add_employee_logs();

insert into employees (name, position, salary)
values ('nguyen van a', 'developer', 1000);

update employees
set salary = 15000000
where id = 1;

delete from employees
where id = 1;

select *
from employee_logs
order by change_time;
