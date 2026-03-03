schedule = YAML.load_file(Rails.root.join('config', 'sidekiq.yml'))

Sidekiq.configure_server do |config|
    Sidekiq::Scheduler.enabled = true 
    Sidekiq.schedule = schedule[:schedule]
end
