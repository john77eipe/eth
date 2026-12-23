{{ codegen.generate_source(
    name='eth_models',
    database_name='DBT',
    schema_name='DBT_JEIPE',
    table_names=['token_transfer_aggs'],
    include_descriptions=True,
    include_data_types=True,
    generate_columns=True
) }}