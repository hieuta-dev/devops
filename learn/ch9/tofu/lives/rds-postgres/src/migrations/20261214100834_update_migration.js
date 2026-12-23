const customers = [
  { name: 'James Anderson', date_of_birth: '1982-04-12', balance: 4200 },
  { name: 'Olivia Taylor', date_of_birth: '1994-08-23', balance: 6300 },
  { name: 'William Thomas', date_of_birth: '1975-11-09', balance: 8500 },
  { name: 'Sophia Martin', date_of_birth: '2000-02-14', balance: 1200 },
  { name: 'Benjamin Clark', date_of_birth: '1963-06-30', balance: 12500 },
  { name: 'Charlotte Lewis', date_of_birth: '1988-01-17', balance: 3750 },
  { name: 'Henry Walker', date_of_birth: '1945-10-05', balance: 9800 },
  { name: 'Amelia Hall', date_of_birth: '1997-12-20', balance: 2400 },
  { name: 'Alexander Young', date_of_birth: '1958-05-28', balance: 15300 },
  { name: 'Isabella King', date_of_birth: '1990-09-11', balance: 5400 }
];

exports.up = async function(knex) {
  await knex('customers').insert(customers);
};

exports.down = async function(knex) {
  for (const customer of customers) {
    await knex('customers')
      .where(customer)
      .delete();
  }
};