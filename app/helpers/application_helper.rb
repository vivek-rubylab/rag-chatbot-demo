module ApplicationHelper
  # Renders LLM markdown to safe HTML — no gems required.
  # Handles: **bold**, *italic*, standalone bold heading lines,
  #          bullet lists, numbered lists, paragraphs.
  def chat_markdown(text)
    return "" if text.blank?

    html    = ERB::Util.html_escape(text.to_s)
    lines   = html.split("\n")
    output  = []
    in_ul   = false
    in_ol   = false

    lines.each do |line|
      if line =~ /\A\s*[-*]\s+(.+)/
        # Bullet list item
        unless in_ul
          close_lists(output, in_ul: in_ul, in_ol: in_ol)
          in_ol = false
          output << "<ul>"
          in_ul = true
        end
        output << "<li>#{inline_formats($1)}</li>"

      elsif line =~ /\A\s*\d+\.\s+(.+)/
        # Numbered list item
        unless in_ol
          close_lists(output, in_ul: in_ul, in_ol: in_ol)
          in_ul = false
          output << "<ol>"
          in_ol = true
        end
        output << "<li>#{inline_formats($1)}</li>"

      elsif line =~ /\A\s*\*\*(.+?)\*\*\s*\z/
        # Standalone line that is entirely bold → render as a heading
        close_lists(output, in_ul: in_ul, in_ol: in_ol)
        in_ul = in_ol = false
        output << "<p class=\"msg-heading\">#{ERB::Util.html_escape($1)}</p>"

      else
        close_lists(output, in_ul: in_ul, in_ol: in_ol)
        in_ul = in_ol = false
        formatted = inline_formats(line)
        output << formatted unless formatted.strip.empty?
      end
    end

    close_lists(output, in_ul: in_ul, in_ol: in_ol)

    # Wrap consecutive non-list, non-heading lines into paragraphs
    result = []
    buffer = []

    output.each do |chunk|
      if chunk.start_with?("<ul>", "<ol>", "<p class=\"msg-heading\">")
        result << "<p>#{buffer.join("<br>")}</p>" if buffer.any?
        buffer = []
        result << chunk
      else
        buffer << chunk
      end
    end
    result << "<p>#{buffer.join("<br>")}</p>" if buffer.any?

    result.join("\n").html_safe
  end

  private

  def inline_formats(text)
    text = text.gsub(/\*\*(.+?)\*\*/, '<strong>\1</strong>')
    text = text.gsub(/\*(.+?)\*/,     '<em>\1</em>')
    text
  end

  def close_lists(output, in_ul:, in_ol:)
    output << "</ul>" if in_ul
    output << "</ol>" if in_ol
  end
end
