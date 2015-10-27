# This action adds all global labels to each repository the "services" team is
# added to. These labels can then be used in the other actions.
#
module Action
  LABELS = {
    'size/XS'      => '068D00',
    'size/S'       => '64B400',
    'size/M'       => 'EAB000',
    'size/L'       => 'EA8800',
    'size/XL'      => 'EA3D00',
    'size/XXL'     => 'EA0000',
    'lgtm'         => '15DE00',
    'priority/P0'  => 'DB0119',
    'priority/P1'  => 'E64D0A',
    'priority/P2'  => 'FAC200',
    'priority/P3'  => 'FEF1B0',
    'needs rebase' => 'AFAFAF'
  }.freeze

  def trigger_if_event
    'team_add'
  end

  def trigger_if_true
    return unless repository_name == 'blendle/test'

    payload['team']['name'] != services_team_name && labels_mismatch?
  end

  def action
    LABELS.each { |name, color| add_label(name, color) }
  end

  private

  def add_label(name, color)
    return if remote_labels.include?(name)

    gh.add_label(repository_name, name, color)
  end

  def labels_mismatch?
    (LABELS.keys - remote_labels).any?
  end

  def remote_labels
    @remote_labels ||= gh.labels(repository_name).map(&:name)
  end
end
