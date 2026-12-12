# frozen_string_literal: true

module DetectMemoryLeaks
  COMPLETED_MARKER = "tulirb memory check completed"

  # Covers both ways the extension holds its working memory: small inputs and large inputs.
  # Prints the marker it is given once it has run to the end.
  SCRIPT = <<~RUBY
    large = Array.new(2_000) { |i| i + 0.5 }

    100.times do
      Tulirb.ema([[2, 4, 6]], period: 5)
      Tulirb.macd([large], short_period: 12, long_period: 26, signal_period: 9)
    end

    puts(ARGV.fetch(0))
  RUBY

  def linux?
    RbConfig::CONFIG["host_os"].include?("linux")
  end

  def silence_stream(stream)
    old_stream = stream.dup
    stream.reopen(File::NULL)
    stream.sync = true
    yield
  ensure
    stream.reopen(old_stream)
  end

  def reenable_task_with_prereqs(task_name)
    task = Rake::Task[task_name]
    return unless task.already_invoked # Skip if task hasn't run before

    task.prerequisite_tasks.each { |prereq| reenable_task_with_prereqs(prereq) } # Recursively reset prerequisites
    task.reenable # Reset the main task itself
  end

  # Ruby only frees its own memory on exit when asked to, from Ruby 3.3. Without that, its memory
  # fills the report, which LeakSanitizer cuts off after 5000 leaks, and hides those of the extension.
  def leaks_detectable?
    Gem::Version.new(RUBY_VERSION) >= Gem::Version.new("3.3")
  end

  def sanitizer_env
    asan_path = `gcc -print-file-name=libasan.so`.strip
    raise("AddressSanitizer runtime not found, `gcc` reported: #{asan_path}") unless File.exist?(asan_path)

    options = leaks_detectable? ? { "RUBY_FREE_AT_EXIT" => "1" } : { "ASAN_OPTIONS" => "detect_leaks=0" }
    options.merge("LD_PRELOAD" => asan_path)
  end

  def detect_memory_leaks!
    puts("Running memory leak detection with AddressSanitizer")
    puts("Leaks can only be detected from Ruby 3.3, checking for other memory errors only") unless leaks_detectable?
    command = [RbConfig.ruby, "-Ilib", "-rtulirb", "-e", SCRIPT, COMPLETED_MARKER]
    output, error, status = Open3.capture3(sanitizer_env, *command)
    check_sanitizer_report!(output, error, status)
    puts(leaks_detectable? ? "No memory leaks detected in C extension" : "No memory errors detected in C extension")
  end

  def check_sanitizer_report!(output, error, status)
    errors = error.split("\n\n").select { |report| allocated_by_extension?(report) }
    raise("Memory leaks detected in C extension:\n\n#{errors.join("\n\n")}") if errors.any?

    # Without the marker the script never ran to the end, e.g. the extension failed to load or crashed.
    return if output.include?(COMPLETED_MARKER)

    raise("Memory leak detection did not complete (#{status}):\n\n#{error}")
  end

  # Ruby can still leave some of its own memory behind, including allocations it made while the
  # extension was on the stack. Only the memory that the extension asked for itself counts.
  def allocated_by_extension?(report)
    frames = report.lines.grep(/^\s*#\d+ /).drop(1)
    # Skip the frames of the allocator itself (malloc, ruby_xmalloc, ...) to get to the code that asked for the memory.
    caller_frame = frames.find { |frame| !frame.match?(/ in \S*(?:m|c|re)alloc/) }
    caller_frame.to_s.include?("ext/tulirb")
  end
end

require("bundler/gem_tasks")
require("rake/testtask")

Rake::TestTask.new(:test) do |t|
  t.libs << "test"
  t.libs << "lib"
  t.test_files = FileList["test/**/test_*.rb"]
end

require("rubocop/rake_task")
RuboCop::RakeTask.new

require("rake/extensiontask")
task(build: :compile)
Rake::ExtensionTask.new("tulirb") do |ext|
  ext.lib_dir = "lib/tulirb"
end

task(detect_memory_leaks: :clobber) do
  include(DetectMemoryLeaks)

  unless linux?
    puts("Skipping memory leak detection: it relies on AddressSanitizer with LD_PRELOAD (Linux only)")
    next
  end

  require("open3")
  ENV["SANITIZE"] = "true"
  silence_stream($stderr) { Rake::Task["compile"].invoke }

  begin
    detect_memory_leaks!
  ensure
    reenable_task_with_prereqs("clobber")
    Rake::Task["clobber"].invoke
    ENV["SANITIZE"] = "false"
    reenable_task_with_prereqs("clobber")
    reenable_task_with_prereqs("compile")
  end
end

task(default: %i[detect_memory_leaks compile test rubocop clobber])
