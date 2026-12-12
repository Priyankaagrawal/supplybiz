import { nativeTestOperator } from './native-test-operator';

describe('Native fixture operator isolation', () => {
  const before=process.env.LEDGER_TEST_ADMIN_URL;
  const runtime='postgresql://runtime@localhost:5432/synthetic_test';
  afterEach(()=>{if(before===undefined)delete process.env.LEDGER_TEST_ADMIN_URL;else process.env.LEDGER_TEST_ADMIN_URL=before;});
  it('requires a separately configured operator before fixture DDL',()=>{
    delete process.env.LEDGER_TEST_ADMIN_URL;
    expect(()=>nativeTestOperator(runtime)).toThrow('operator URL required');
  });
  it('rejects remote, non-test and non-Postgres operator targets',()=>{
    for(const url of ['postgresql://operator@remote.invalid/synthetic_test','postgresql://operator@localhost/supplybiz','https://localhost/synthetic_test']) {
      process.env.LEDGER_TEST_ADMIN_URL=url;
      expect(()=>nativeTestOperator(runtime)).toThrow('Dedicated local test database');
    }
  });
  it('rejects mismatched database, host or port instead of running fixture DDL elsewhere',()=>{
    for(const url of ['postgresql://operator@localhost/other_test','postgresql://operator@127.0.0.1/synthetic_test','postgresql://operator@localhost:6543/synthetic_test']) {
      process.env.LEDGER_TEST_ADMIN_URL=url;
      expect(()=>nativeTestOperator(runtime)).toThrow('same isolated database');
    }
  });
  it('rejects an unsafe runtime even when an operator target is safe',()=>{
    process.env.LEDGER_TEST_ADMIN_URL='postgresql://operator@localhost/synthetic_test';
    expect(()=>nativeTestOperator('postgresql://runtime@localhost/supplybiz')).toThrow('Dedicated local test database');
  });
  it('constructs the guarded local fixture operator without connecting or altering application credentials',async()=>{
    process.env.LEDGER_TEST_ADMIN_URL='postgresql://operator@localhost/synthetic_test';
    const databaseBefore=process.env.DATABASE_URL;
    const operator=nativeTestOperator(runtime);
    expect(process.env.DATABASE_URL).toBe(databaseBefore);
    await operator.$disconnect();
  });
});
