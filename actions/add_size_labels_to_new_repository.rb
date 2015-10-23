# This action adds the "size/*" labels to each repository the "services" team is
# added to. These labels are then used in the `add_size_label_to_pr` action.
#
module Action
  SIZE_LABELS = {
    'size/XS'  => '068D00',
    'size/S'   => '64B400',
    'size/M'   => 'EAB000',
    'size/L'   => 'EA8800',
    'size/XL'  => 'EA3D00',
    'size/XXL' => 'EA0000'
  }.freeze

  def trigger_if_event
    'team_add'
  end

  def trigger_if_true
    payload['team']['name'] == 'services'
  end

  def action
    SIZE_LABELS.each { |name, color| gh.add_label(repository_name, name, color) }
  end
end
