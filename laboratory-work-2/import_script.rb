include Java

import 'org.apache.hadoop.hbase.client.ConnectionFactory'
import 'org.apache.hadoop.hbase.client.Put'
import 'org.apache.hadoop.hbase.util.Bytes'
import 'org.apache.hadoop.hbase.TableName'
import 'javax.xml.stream.XMLInputFactory'
import 'javax.xml.stream.XMLStreamConstants'
import 'java.io.FileInputStream'

def to_bytes(value)
  Bytes.toBytes(value.to_s)
end

def save_food(table, food_data)
  code = food_data['Food_Code']
  return false unless code

  put = Put.new(to_bytes(code))

  food_data.each do |field, value|
    next if field == 'Food_Code'
    put.addColumn(to_bytes('facts'), to_bytes(field), to_bytes(value))
  end

  table.table.put(put)
  true
end

configuration = @hbase.configuration
conn = ConnectionFactory.createConnection(configuration)
admin = conn.getAdmin

foods_table = TableName.valueOf('foods')

unless admin.tableExists(foods_table)
  puts "Creating table foods..."
  create 'foods', 'facts'
end

xml_file = '/scripts/food_display_table.xml'

stream_factory = XMLInputFactory.newInstance
stream = stream_factory.createXMLStreamReader(
  FileInputStream.new(xml_file)
)

foods = @hbase.getTable(foods_table)

record = {}
text_value = ''
imported = 0

puts "Reading #{xml_file}..."

while stream.hasNext
  event = stream.next

  case event

  when XMLStreamConstants::START_ELEMENT
    element = stream.getLocalName

    if element == 'Food_Display_Row'
      record.clear
    end

    text_value = ''

  when XMLStreamConstants::CHARACTERS
    text_value << stream.getText

  when XMLStreamConstants::END_ELEMENT
    element = stream.getLocalName

    if element == 'Food_Display_Row'
      if save_food(foods, record)
        imported += 1
        puts "Loaded: #{record['Display_Name']}"
      end

    elsif element != 'Food_Display_Table'
      record[element] = text_value.strip
    end

  end
end

puts "Import completed. Rows imported: #{imported}"

foods.close

puts "Checking record with key 12345..."
get 'foods', '12345'

exit