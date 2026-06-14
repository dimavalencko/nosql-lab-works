include Java

import 'org.apache.hadoop.hbase.client.ConnectionFactory'
import 'org.apache.hadoop.hbase.client.Put'
import 'org.apache.hadoop.hbase.util.Bytes'
import 'org.apache.hadoop.hbase.TableName'

def bytes(value)
  Bytes.toBytes(value.to_s)
end

def insert_record(table_name, row_key, values)
  htable = @hbase.getTable(table_name)

  mutation = Put.new(bytes(row_key))

  values.each_pair do |column, value|
    family, qualifier = column.split(':', 2)

    mutation.addColumn(
      bytes(family),
      bytes(qualifier || ''),
      bytes(value)
    )
  end

  htable.table.put(mutation)

  puts "Added row: #{row_key}"

  htable.close
end

configuration = @hbase.configuration
conn = ConnectionFactory.createConnection(configuration)
admin = conn.getAdmin

wiki_table = TableName.valueOf('wiki')

unless admin.tableExists(wiki_table)
  puts "Creating table wiki..."
  create 'wiki', 'text', 'revision'
end

puts 'Inserting sample article...'

article = {
  'text' => 'Some article text',
  'revision:author' => 'jschmoe',
  'revision:comment' => 'no comment'
}

insert_record(
  'wiki',
  'Some title',
  article
)

puts 'Checking table contents...'

count 'wiki'
scan 'wiki'

exit