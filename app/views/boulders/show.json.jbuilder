json.partial! "boulder", locals: { boulder: @boulder }

json.tags @boulder.tags do |tag|
  json.extract! tag, :id, :tag, :category
end