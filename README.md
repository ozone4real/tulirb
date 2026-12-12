# Tulirb
Ruby bindings for the [Tulip indicators technical analysis indicator library](https://tulipindicators.org/). This can be used to build tools for financial markets trading and technical analysis in Ruby.

## Requires
Ruby >= 3.0

## Installation

Install the gem and add to the application's Gemfile by executing:

    $ bundle add tulirb

If bundler is not being used to manage dependencies, install the gem by executing:

    $ gem install tulirb

## Usage

This library consists of a single module: `Tulirb`. All indicator functions are singleton methods of this module. All methods have the same interface, they take a 2d array of inputs as the first argument and relevant options as kwargs. The output is a 2d array of the result(s).

Example:

```ruby
require("tulirb")

# Exponential Moving Average
Tulirb.ema([[1.2, 1.5, 1, 1.8]], period: 3) # => [[1.2, 1.35, 1.175, 1.4875]]

# Stochastic Oscillator
Tulirb.stoch(
    [
        [30, 35, 40, 25, 20, 23, 56, 24, 87],
        [18, 22, 20, 24, 25, 63, 23, 100, 65],
        [45, 60, 35, 50, 30, 43, 23, 109, 87],
    ],
    k_period: 3,
    k_slowing_period: 3,
    d_period: 3
) # => [[650, 720.2020202020201, 120.20202020202017], [480.80808080808083, 690.0673400673401, 496.80134680134677]]
```

All inputs of an indicator must be arrays of numbers of the same size. A method returns `nil` when the inputs are shorter than what the indicator needs for the given options (e.g. 2 values with `period: 5`). It raises:

- `TypeError` when `inputs` is not a 2d array, or when an input value or an option is not a number.
- `ArgumentError` when the number of inputs is wrong, the inputs have different sizes, or the options are invalid for the indicator (e.g. `period: 0`).

## Documentation
Find documentation for all indicator functions [here](https://www.rubydoc.info/github/ozone4real/tulirb/main/Tulirb). Information about the inputs, options and outputs of each indicator, in the order they are expected and returned, is also available in the `Tulirb::INDICATORS_INFO` hash.

## Development

After checking out the repo, run `bin/setup` to install dependencies. Then, run `rake` to compile the C extension, detect memory leaks in the C extension, and run tests. [AddressSanitizer](https://github.com/google/sanitizers/wiki/addresssanitizer) is used to detect leaks and other memory issues in the C extension. This check only runs on Linux, where leaks can be detected from Ruby 3.3, and is skipped on other operating systems, so I recommend running the `rake` command with Docker for a Linux environment. A Dockerfile and docker-compose.yml file are in the root directory to help with this. You can run `rake` with Docker by executing:

    $ docker compose run tulirb rake

You can also run `bin/console` for an interactive prompt that will allow you to experiment.

To install this gem onto your local machine, run `bundle exec rake install`. To release a new version, update the version number in `version.rb`, and then run `bundle exec rake release`, which will create a git tag for the version, push git commits and the created tag, and push the `.gem` file to [rubygems.org](https://rubygems.org).

## Contributing

Bug reports and pull requests are welcome on GitHub at https://github.com/ozone4real/tulirb. This project is intended to be a safe, welcoming space for collaboration, and contributors are expected to adhere to the [code of conduct](https://github.com/ozone4real/tulirb/blob/main/CODE_OF_CONDUCT.md).

## License

The Ruby wrapper (everything in this repository except `ext/tulirb/tiamalgamation.c`) is available as open source under the terms of the [MIT License](LICENSE.txt).

The gem bundles [Tulip Indicators](https://tulipindicators.org/) (`ext/tulirb/tiamalgamation.c`, Copyright (c) 2010-2018 Tulip Charts LLC), which is compiled into the extension and is licensed under the [GNU Lesser General Public License](licenses/tulipindicators/COPYING.LESSER), version 3 or later. The LGPL adds permissions to the [GNU General Public License](licenses/tulipindicators/COPYING), so a copy of both is included in `licenses/tulipindicators`. If you distribute software that includes this gem, the terms of the LGPL apply to that part of it.

## Code of Conduct

Everyone interacting in the Tulirb project's codebases, issue trackers, chat rooms, and mailing lists is expected to follow the [code of conduct](https://github.com/ozone4real/tulirb/blob/main/CODE_OF_CONDUCT.md).
