require File.dirname(__FILE__) + '/spec_helper'

describe Redis::Namespace do
  let(:redis) { double(Redis, unhandled: "OK", flushdb: "OK") }
  let(:namespaced) { Redis::Namespace.new(:ns, redis: redis) }

  [:unhandled, :flushdb].each do |command|
    it "does not pass #{command} through to redis" do
      expect(namespaced).not_to respond_to(command)
      expect { namespaced.public_send(command) }.to raise_error(NoMethodError)
    end
  end
end
